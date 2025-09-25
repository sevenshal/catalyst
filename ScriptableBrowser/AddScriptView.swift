
import SwiftUI

struct AddScriptView: View {
    @State private var name: String = ""
    @State private var script: String = ""
    
    var onSave: (UserScript) -> Void
    
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                TextField("Script Name", text: $name)
                Section(header: Text("JavaScript Code")) {
                    TextEditor(text: $script)
                        .font(.custom("Menlo", size: 14))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .frame(height: 300)
                }
            }
            .navigationTitle("Add New Script")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    if !name.isEmpty && !script.isEmpty {
                        let newScript = UserScript(name: name, script: script)
                        onSave(newScript)
                        dismiss()
                    }
                }
            )
        }
    }
}
