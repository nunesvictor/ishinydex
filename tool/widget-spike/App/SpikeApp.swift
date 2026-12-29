import SwiftUI
import WidgetKit

@main
struct SpikeApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @State private var count = Shared.count
    @Environment(\.scenePhase) private var phase

    var body: some View {
        VStack(spacing: 24) {
            Text("Teste do widget").font(.title2.bold())
            Text(Shared.groupOK ? "App Group: OK" : "App Group: FALHOU")
                .font(.headline)
                .foregroundStyle(Shared.groupOK ? .green : .red)
            Text(Shared.group).font(.caption).foregroundStyle(.secondary)
            Text("\(count)").font(.system(size: 72, weight: .bold))
            Button("+1") { set(count + 1) }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            Button("Zerar") { set(0) }
            Text("Adicione o widget \"Widget Teste\" na tela de início: ele mostra este mesmo número, e o +1 dele soma aqui.")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
        .padding()
        // Ao voltar ao app, lê o número de novo: o widget pode ter somado.
        .onChange(of: phase) { _, now in
            if now == .active { count = Shared.count }
        }
    }

    private func set(_ value: Int) {
        Shared.count = value
        count = value
        WidgetCenter.shared.reloadAllTimelines()
    }
}
