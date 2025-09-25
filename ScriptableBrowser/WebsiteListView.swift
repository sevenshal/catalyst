
import SwiftUI

struct WebsiteListView: View {
    private let websitesKey = "websites"
    private let scriptsKey = "userScripts"
    @State private var websites: [Website] = []
    @State private var availableScripts: [UserScript] = [] // To hold all available scripts
    @State private var isAddingWebsite = false
    @State private var selectedWebsiteForEdit: Website? // To hold the website being edited
    @State private var isShowingEditSheet = false // To control the edit sheet presentation
    
    var body: some View {
        NavigationView {
            List {
                ForEach(websites) { website in
                    // Safely unwrap the URL
                    if let url = URL(string: website.url) {
                        // Find the script associated with this website
                        let scriptToInject = availableScripts.first(where: { $0.id == website.scriptID })?.script
                        
                        NavigationLink(destination: WebView(url: url, script: scriptToInject)) {
                            VStack(alignment: .leading) {
                                Text(website.name)
                                if let scriptName = availableScripts.first(where: { $0.id == website.scriptID })?.name {
                                    Text("Script: \(scriptName)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                if let index = websites.firstIndex(where: { $0.id == website.id }) {
                                    deleteWebsite(at: IndexSet(integer: index))
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }

                            Button {
                                selectedWebsiteForEdit = website
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                    } else {
                        Text("Invalid URL for \(website.name)")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Catalyst")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: ScriptListView()) {
                        Image(systemName: "scroll")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isAddingWebsite = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isAddingWebsite) {
                AddWebsiteView(availableScripts: availableScripts) { newWebsite in
                    websites.append(newWebsite)
                }
            }
            .sheet(item: $selectedWebsiteForEdit) { websiteToEdit in
                // Use .sheet(item:) for easier binding and dismissal
                EditWebsiteView(website: Binding(get: { websiteToEdit }, set: { updatedWebsite in
                    if let index = websites.firstIndex(where: { $0.id == updatedWebsite.id }) {
                        websites[index] = updatedWebsite
                    }
                }), availableScripts: availableScripts)
            }
            .onAppear(perform: loadData)
            .onChange(of: websites, perform: { _ in saveData() })
        }
    }

    private func deleteWebsite(at offsets: IndexSet) {
        websites.remove(atOffsets: offsets)
    }

    private func loadData() {
        // Load websites
        if let data = UserDefaults.standard.data(forKey: websitesKey) {
            if let decodedWebsites = try? JSONDecoder().decode([Website].self, from: data) {
                self.websites = decodedWebsites
            }
        }
        // Load scripts
        if let data = UserDefaults.standard.data(forKey: scriptsKey) {
            if let decodedScripts = try? JSONDecoder().decode([UserScript].self, from: data) {
                self.availableScripts = decodedScripts
            }
        }
        
        // If no websites loaded, provide sample data
        if self.websites.isEmpty {
            self.websites = [
                Website(name: "Google", url: "https://www.google.com", scriptID: nil),
                Website(name: "Apple", url: "https://www.apple.com", scriptID: nil)
            ]
        }
    }

    private func saveData() {
        if let data = try? JSONEncoder().encode(websites) {
            UserDefaults.standard.set(data, forKey: websitesKey)
        }
    }
}

struct WebsiteListView_Previews: PreviewProvider {
    static var previews: some View {
        WebsiteListView()
    }
}
