
import SwiftUI

struct EditWebsiteView: View {
    @Binding var website: Website // Binding to the website being edited
    let availableScripts: [UserScript]
    
    @State private var name: String
    @State private var url: String
    @State private var selectedScriptID: UUID?
    @State private var isShowingScriptSelection = false
    
    @Environment(\.dismiss) var dismiss

    init(website: Binding<Website>, availableScripts: [UserScript]) {
        self._website = website
        self.availableScripts = availableScripts
        
        // Initialize @State properties from the binding
        self._name = State(initialValue: website.wrappedValue.name)
        self._url = State(initialValue: website.wrappedValue.url)
        self._selectedScriptID = State(initialValue: website.wrappedValue.scriptID)
    }

    var body: some View {
        NavigationView {
            Form {
                TextField("Name", text: $name)
                TextField("URL", text: $url)
                    .keyboardType(.URL)
                    .autocapitalization(.none)
                
                Button(action: {
                    isShowingScriptSelection = true
                }) {
                    HStack {
                        Text("Script")
                        Spacer()
                        Text(selectedScriptID.flatMap { id in
                            availableScripts.first(where: { $0.id == id })?.name
                        } ?? "None")
                        .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Edit Website")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    if !name.isEmpty && !url.isEmpty {
                        let fullUrl = url.hasPrefix("http://") || url.hasPrefix("https://") ? url : "https://" + url
                        // Update the binding directly
                        website.name = name
                        website.url = fullUrl
                        website.scriptID = selectedScriptID
                        dismiss()
                    }
                }
            )
            .sheet(isPresented: $isShowingScriptSelection) {
                ScriptSelectionView(selectedScriptID: $selectedScriptID, availableScripts: availableScripts)
            }
        }
    }
}
