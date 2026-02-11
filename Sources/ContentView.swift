import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct ContentView: View {
    @StateObject private var userManager = UserManager()
    @StateObject private var transferManager = TransferManager()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Mac User Bridge")
                .font(.largeTitle)
                .bold()
                .padding(.top, 20)
            
            if userManager.availableUsers.isEmpty {
                Text("No other users found.")
                    .font(.title2)
                    .foregroundColor(.secondary)
            } else {
                Text("Drag files onto a user to send")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: 20) {
                    ForEach(userManager.availableUsers) { user in
                        UserDropTarget(user: user, transferManager: transferManager)
                    }
                }
                .padding()
            }
            
            Divider()
            
            VStack(alignment: .leading) {
                HStack {
                    Text("My Inbox")
                        .font(.headline)
                    Spacer()
                    Button(action: openInbox) {
                        Image(systemName: "folder")
                        Text("Open Folder")
                    }
                }
                .padding(.horizontal)
                
                if transferManager.receivedFiles.isEmpty {
                    Text("No files received yet.")
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    List(transferManager.receivedFiles, id: \.path) { file in
                        HStack {
                            Image(nsImage: NSWorkspace.shared.icon(forFile: file.path))
                                .resizable()
                                .frame(width: 32, height: 32)
                            
                            VStack(alignment: .leading) {
                                Text(file.lastPathComponent)
                                    .font(.body)
                                Text(file.path)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .truncationMode(.middle)
                            }
                            
                            Spacer()
                            
                            Button("Open") {
                                NSWorkspace.shared.activateFileViewerSelecting([file])
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .listStyle(.inset)
                }
            }
        }
        .frame(minWidth: 500, minHeight: 600)
        .onAppear {
            userManager.ensureBridgeStructure()
            transferManager.setupInboxMonitoring()
            // Scan immediately too just in case
            transferManager.scanInbox()
        }
    }
    
    func openInbox() {
        let user = NSUserName()
        let path = "/Users/Shared/MacUserBridge/\(user)/Inbox"
        NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: path)
    }
}

struct UserDropTarget: View {
    let user: User
    @ObservedObject var transferManager: TransferManager
    @State private var isTargeted = false
    
    var body: some View {
        VStack {
            Image(nsImage: user.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .foregroundColor(isTargeted ? .accentColor : .primary)
            
            Text(user.fullName)
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isTargeted ? Color.accentColor.opacity(0.1) : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isTargeted ? Color.accentColor : Color.secondary.opacity(0.2), lineWidth: 2)
                )
        )
        .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
            transferManager.handleDrop(providers: providers, to: user.username)
            return true
        }
    }
}
