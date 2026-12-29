import AppIntents
import SwiftUI
import WidgetKit

struct Entry: TimelineEntry {
    let date: Date
    let count: Int
    let groupOK: Bool
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: .now, count: 0, groupOK: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [current()], policy: .never))
    }

    private func current() -> Entry {
        Entry(date: .now, count: Shared.count, groupOK: Shared.groupOK)
    }
}

/// O +1 do widget (widget interativo, iOS 17): roda na extensão, sem abrir
/// o app, e grava no App Group.
struct PlusOne: AppIntent {
    static var title: LocalizedStringResource = "+1"

    func perform() async throws -> some IntentResult {
        Shared.count += 1
        return .result()
    }
}

struct SpikeWidgetView: View {
    let entry: Entry

    var body: some View {
        VStack(spacing: 6) {
            Text(entry.groupOK ? "App Group OK" : "Sem App Group")
                .font(.caption2)
                .foregroundStyle(entry.groupOK ? .green : .red)
            Text("\(entry.count)").font(.system(size: 40, weight: .bold))
            Button(intent: PlusOne()) {
                Text("+1").font(.headline)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct SpikeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SpikeWidget", provider: Provider()) { entry in
            SpikeWidgetView(entry: entry)
        }
        .configurationDisplayName("Widget Teste")
        .description("Teste do App Group (#340).")
        .supportedFamilies([.systemSmall])
    }
}
