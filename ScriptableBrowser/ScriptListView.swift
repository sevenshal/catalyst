
import SwiftUI

struct ScriptListView: View {
    private let scriptsKey = "userScripts"
    @State private var scripts: [UserScript] = []
    @State private var isAddingScript = false
    @State private var selectedScriptForEdit: UserScript? // To hold the script being edited
    
    var body: some View {
        List {
            ForEach(scripts) { script in
                VStack(alignment: .leading) {
                    Text(script.name).font(.headline)
                    Text(script.script)
                        .font(.system(.body, design: .monospaced))
                        .lineLimit(3)
                        .foregroundColor(.gray)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        if let index = scripts.firstIndex(where: { $0.id == script.id }) {
                            deleteScript(at: IndexSet(integer: index))
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        selectedScriptForEdit = script
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    .tint(.blue)
                }
            }
        }
        .navigationTitle("My Scripts")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    isAddingScript = true
                }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $isAddingScript) {
            AddScriptView { newScript in
                scripts.append(newScript)
            }
        }
        .sheet(item: $selectedScriptForEdit) { scriptToEdit in
            EditScriptView(script: Binding(get: { scriptToEdit }, set: { updatedScript in
                if let index = scripts.firstIndex(where: { $0.id == updatedScript.id }) {
                    scripts[index] = updatedScript
                }
            }))
        }
        .onAppear(perform: loadData)
        .onChange(of: scripts, perform: { _ in saveData() })
    }
    
    private func deleteScript(at offsets: IndexSet) {
        scripts.remove(atOffsets: offsets)
    }

    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: scriptsKey) {
            if let decodedScripts = try? JSONDecoder().decode([UserScript].self, from: data) {
                self.scripts = decodedScripts
                return
            }
        }
        // If loading fails or no data, start with an empty array
        self.scripts = []
    }
    
    private func saveData() {
        if let data = try? JSONEncoder().encode(scripts) {
            UserDefaults.standard.set(data, forKey: scriptsKey)
        }
    }
}

struct ScriptListView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ScriptListView()
        }
    }
}
