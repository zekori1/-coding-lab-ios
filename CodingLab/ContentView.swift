import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TaskStore
    @AppStorage("runnerURL") private var runnerURL = RunnerClient.defaultURL
    @Binding var appearance: String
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
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: appearance == "dark" ? "sun.max.fill" : "moon.fill") } } }
            .sheet(item: $selectedTask) { task in TaskView(task: task, runnerURL: runnerURL) }
            .sheet(isPresented: $showSettings) { SettingsView(runnerURL: $runnerURL, appearance: $appearance) }
        }
    }
}

struct SettingsView: View {
    @Binding var runnerURL: String
    @Binding var appearance: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Внешний вид") {
                    Picker("Тема", selection: $appearance) {
                        Text("Системная").tag("system")
                        Text("Светлая").tag("light")
                        Text("Тёмная").tag("dark")
                    }
                    .pickerStyle(.segmented)
                    Label(appearance == "dark" ? "Включена чёрная тема" : "Тему можно изменить в любой момент", systemImage: appearance == "dark" ? "moon.fill" : "circle.lefthalf.filled")
                        .foregroundStyle(.secondary)
                }
                Section("Python runner на Mac") {
                    TextField("http://192.168.0.10:8765", text: $runnerURL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Text("На iPhone укажи IP-адрес Mac в локальной сети. На симуляторе можно оставить 127.0.0.1.").font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Настройки")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } } }
        }
    }
}
