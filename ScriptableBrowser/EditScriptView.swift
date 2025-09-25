
import SwiftUI

struct EditScriptView: View {
    @Binding var script: UserScript // Binding to the script being edited
    
    @State private var name: String
    @State private var code: String
    
    @Environment(\.dismiss) var dismiss

    init(script: Binding<UserScript>) {
        self._script = script
        
        // Initialize @State properties from the binding
        self._name = State(initialValue: script.wrappedValue.name)
        self._code = State(initialValue: script.wrappedValue.script)
    }

    var body: some View {
        NavigationView {
            Form {
                TextField("Script Name", text: $name)
                Section(header: Text("JavaScript Code")) {
                    TextEditor(text: $code)
                        .font(.system(.body, design: .monospaced))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .frame(height: 300)
                }
            }
            .navigationTitle("Edit Script")
            .navigationBarItems(
                leading: Button("Cancel") {
                    dismiss()
                },
                trailing: Button("Save") {
                    if !name.isEmpty && !code.isEmpty {
                        // Update the binding directly
                        script.name = name
                        script.script = code
                        dismiss()
                    }
                }
            )
        }
    }
}
