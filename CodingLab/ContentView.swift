import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TaskStore
    @AppStorage("runnerURL") private var runnerURL = RunnerClient.defaultURL
    @State private var selectedTask: CodingTask?
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            List(store.tasks) { task in
                Button { selectedTask = task } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(task.category.uppercased()).font(.caption).foregroundStyle(.green)
                        Text(task.title).font(.headline).foregroundStyle(.primary)
                        Text(task.prompt).font(.subheadline).foregroundStyle(.secondary)
                    }.padding(.vertical, 6)
                }
            }
            .navigationTitle("Coding Lab")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gear") } } }
            .sheet(item: $selectedTask) { task in TaskView(task: task, runnerURL: runnerURL) }
            .sheet(isPresented: $showSettings) { SettingsView(runnerURL: $runnerURL) }
        }
    }
}

struct SettingsView: View {
    @Binding var runnerURL: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section("Python runner на Mac") {
                    TextField("http://192.168.0.10:8765", text: $runnerURL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("На iPhone укажи IP-адрес Mac в локальной сети. На симуляторе можно оставить 127.0.0.1.").font(.footnote).foregroundStyle(.secondary)
                }
            }.navigationTitle("Настройки").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } } }
        }
    }
}
