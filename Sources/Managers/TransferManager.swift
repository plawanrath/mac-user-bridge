import Foundation
import Combine
import AppKit
import UniformTypeIdentifiers

class TransferManager: ObservableObject {
    @Published var receivedFiles: [URL] = []
    
    private var inboxMonitor: DispatchSourceFileSystemObject?
    private var inboxURL: URL?
    
    init() {
        // Assume current user setup is done by UserManager or here
        setupInboxMonitoring()
    }
    
    func setupInboxMonitoring() {
        let currentUserName = NSUserName()
        let path = "/Users/Shared/MacUserBridge/\(currentUserName)/Inbox"
        let url = URL(fileURLWithPath: path)
        self.inboxURL = url
        
        let fileDescriptor = open(path, O_EVTONLY)
        guard fileDescriptor != -1 else {
            // Probably doesn't exist yet, retry later or create
            return
        }
        
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fileDescriptor, eventMask: .write, queue: DispatchQueue.global())
        
        source.setEventHandler { [weak self] in
            self?.scanInbox()
        }
        
        source.setCancelHandler {
            close(fileDescriptor)
        }
        
        source.resume()
        self.inboxMonitor = source
    }
    
    func scanInbox() {
        guard let url = inboxURL else { return }
        
        // List directory contents
        do {
            let files = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
            DispatchQueue.main.async {
                self.receivedFiles = files
            }
        } catch {
            print("Error scanning inbox: \(error)")
        }
    }
    
    // File Drop Logic
    func sendFiles(_ files: [URL], to user: String) {
        // Determine path
        let destination = URL(fileURLWithPath: "/Users/Shared/MacUserBridge/\(user)/Inbox")
        
        // Ensure destination exists (or assume user B ran app once)
        // If not exist, try creating. Note: If user B didn't run app,
        // user A creates user B's folder? That might create permission issues for B later?
        // Actually, shared folder strategy works best if the folder is owned by B or world writable.
        // If A creates it, B might not own it.
        // But since we use 777 permissions, B can delete/move files from it.
        
        if !FileManager.default.fileExists(atPath: destination.path) {
            do {
                try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o777])
            } catch {
                print("Failed to create user B destination: \(error)")
                return
            }
        }
        
        for file in files {
            let destURL = destination.appendingPathComponent(file.lastPathComponent)
            do {
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try FileManager.default.removeItem(at: destURL)
                }
                try FileManager.default.copyItem(at: file, to: destURL)
            } catch {
                print("Failed to transfer \(file.lastPathComponent): \(error)")
            }
        }
    }

    func handleDrop(providers: [NSItemProvider], to username: String) {
        let dispatchGroup = DispatchGroup()
        var fileURLs: [URL] = []
        let lock = DispatchQueue(label: "com.macuserbridge.fileLock")
        
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                dispatchGroup.enter()
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { (item, error) in
                    defer { dispatchGroup.leave() }
                    
                    if let error = error {
                        print("Error loading item: \(error.localizedDescription)")
                        return
                    }
                    
                    var urlFound: URL?
                    if let data = item as? Data {
                        urlFound = URL(dataRepresentation: data, relativeTo: nil)
                    } else if let url = item as? URL {
                        urlFound = url
                    }
                    
                    if let validURL = urlFound {
                        lock.sync {
                            fileURLs.append(validURL)
                        }
                    }
                }
            }
        }
        
        dispatchGroup.notify(queue: .main) {
            lock.sync {
                if !fileURLs.isEmpty {
                    self.sendFiles(fileURLs, to: username)
                }
            }
        }
    }
}
