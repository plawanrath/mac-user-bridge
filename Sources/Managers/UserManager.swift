import Foundation
import AppKit

struct User: Identifiable, Hashable {
    let id = UUID()
    let username: String
    let homeDirectory: String
    
    var fullName: String {
        return username.capitalized
    }
    
    var icon: NSImage {
        return NSImage(systemSymbolName: "person.circle.fill", accessibilityDescription: nil) ?? NSImage()
    }
    
    static func == (lhs: User, rhs: User) -> Bool {
        return lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

class UserManager: ObservableObject {
    @Published var availableUsers: [User] = []
    @Published var currentUser: User?

    init() {
        findUsers()
    }
    
    func findUsers() {
        let fileManager = FileManager.default
        let currentUsername = NSUserName()
        
        // Setup current user
        let home = NSHomeDirectory()
        self.currentUser = User(username: currentUsername, homeDirectory: home)
        
        // Find other users in /Users
        // Note: This relies on /Users being readable.
        // It filters out system accounts like Shared, Guest, .localized
        do {
            let usersURL = URL(fileURLWithPath: "/Users")
            let content = try fileManager.contentsOfDirectory(at: usersURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
            
            var users: [User] = []
            
            for url in content {
                let name = url.lastPathComponent
                if name == "Shared" || name == "Guest" || name == ".localized" || name == currentUsername {
                    continue
                }
                
                // Basic check if it's a directory
                var isDir: ObjCBool = false
                if fileManager.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue {
                    users.append(User(username: name, homeDirectory: url.path))
                }
            }
            
            DispatchQueue.main.async {
                self.availableUsers = users
            }
            
        } catch {
            print("Error reading /Users: \(error)")
        }
    }
    
    /// Ensures the shared bridge directory structure exists for the current user
    func ensureBridgeStructure() {
        guard let user = currentUser else { return }
        let fileManager = FileManager.default
        
        // /Users/Shared/MacUserBridge
        let sharedRoot = URL(fileURLWithPath: "/Users/Shared/MacUserBridge")
        
        // /Users/Shared/MacUserBridge/{username}
        let userRoot = sharedRoot.appendingPathComponent(user.username)
        
        // /Users/Shared/MacUserBridge/{username}/Inbox
        let inbox = userRoot.appendingPathComponent("Inbox")
        
        do {
            // Create directories if needed
            if !fileManager.fileExists(atPath: inbox.path) {
                try fileManager.createDirectory(at: inbox, withIntermediateDirectories: true, attributes: nil)
            }
            
            // Set permissions to 777 (rwxrwxrwx) to allow others to write
            // Note: In Swift/Foundation setting 777 usually requires specific API or shell
            // Using setAttributes with posix permissions
            let attributes: [FileAttributeKey: Any] = [
                .posixPermissions: 0o777
            ]
            
            // Apply to Inbox
            try fileManager.setAttributes(attributes, ofItemAtPath: inbox.path)
            
            // Also apply to parent folders up to strict necessity? 
            // Actually, /Users/Shared is usually 1777 (sticky bit).
            // We need to ensure /Users/Shared/MacUserBridge/ is traverseable (755 or 777).
            
            try fileManager.setAttributes(attributes, ofItemAtPath: sharedRoot.path)
            try fileManager.setAttributes(attributes, ofItemAtPath: userRoot.path)
            
        } catch {
            print("Failed to setup bridge structure: \(error)")
        }
    }
}
