
import SwiftUI

struct ScriptSelectionView: View {
    @Binding var selectedScriptID: UUID?
    let availableScripts: [UserScript]
    
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                // Option to select no script
                Button("No Script") {
                    selectedScriptID = nil
                    dismiss()
                }
                
                ForEach(availableScripts) { script in
                    Button(action: {
                        selectedScriptID = script.id
                        dismiss()
                    }) {
                        HStack {
                            Text(script.name)
                            Spacer()
                            if selectedScriptID == script.id {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Script")
            .navigationBarItems(trailing: Button("Cancel") {
                dismiss()
            })
        }
    }
}
