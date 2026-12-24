import SwiftUI

struct TaskView: View {
    let task: CodingTask
    let runnerURL: String
    @Environment(\.dismiss) private var dismiss
    @State private var code: String
    @State private var result: RunResponse?
    @State private var errorMessage: String?
    @State private var isRunning = false

    init(task: CodingTask, runnerURL: String) {
        self.task = task
        self.runnerURL = runnerURL
        _code = State(initialValue: task.starterCode)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(task.category.uppercased()).font(.caption).foregroundStyle(.green)
                    Text(task.title).font(.largeTitle.bold())
                    SectionCard(title: "Задание", text: task.prompt)
                    SectionCard(title: "Что нужно сделать", text: task.details)
                    SectionCard(title: "Примеры", text: task.examples, monospaced: true)
                    Text("Твой код").font(.headline)
                    TextEditor(text: $code)
                        .font(.system(.body, design: .monospaced))
                        .frame(minHeight: 240)
                        .padding(8)
                        .background(Color.black.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Button { run() } label: {
                        Label(isRunning ? "Проверяем..." : "Запустить", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunning)
                    if let result { ResultView(result: result) }
                    if let errorMessage { Text(errorMessage).foregroundStyle(.red).padding().background(.red.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 10)) }
                }.padding()
            }
            .navigationTitle("Задание")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } } }
        }
    }

    private func run() {
        isRunning = true; result = nil; errorMessage = nil
        Task {
            do { result = try await RunnerClient().run(task: task, code: code, baseURL: runnerURL) }
            catch { errorMessage = "Runner недоступен: \(error.localizedDescription)" }
            isRunning = false
        }
    }
}

struct SectionCard: View {
    let title: String
    let text: String
    var monospaced = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            Text(text)
                .font(monospaced ? .system(.subheadline, design: .monospaced) : .body)
                .textSelection(.enabled)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.secondary.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ResultView: View {
    let result: RunResponse
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(result.passed ? "PASS" : "FAIL").font(.title2.bold()).foregroundStyle(result.passed ? .green : .red)
            ForEach(result.checks) { check in
                Label { Text(check.message) } icon: { Image(systemName: check.passed ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(check.passed ? .green : .red) }
            }
            if !result.stderr.isEmpty { Text(result.stderr).font(.caption.monospaced()).foregroundStyle(.red) }
        }.padding().background(Color.secondary.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
