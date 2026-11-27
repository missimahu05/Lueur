import WidgetKit
import SwiftUI

// Lueur iOS WidgetKit Extension (add as Widget Extension target in Xcode with App Group: group.com.lueur.app)

struct LueurPayload: Decodable {
    struct Style: Decodable {
        let smartContextual: Bool?
        let showAuthor: Bool?
        let photoMantra: String?
    }
    struct Quote: Decodable {
        let text: String
        let author: String
        let pillar: String
    }
    struct Habit: Decodable {
        let title: String
        let streak: Int
        let completed: Bool
    }
    struct Goal: Decodable {
        let title: String
        let unit: String
        let current: Double
        let target: Double
        let percent: Int
    }
    struct ContextInfo: Decodable {
        let headline: String
        let moodLabel: String
    }

    let style: Style?
    let quotes: [Quote]?
    let currentQuoteIndex: Int?
    let habits: [Habit]?
    let activeGoal: Goal?
    let context: ContextInfo?
}

struct LueurEntry: TimelineEntry {
    let date: Date
    let quoteText: String
    let quoteAuthor: String
    let headline: String
    let goalTitle: String
    let goalPercent: Int
    let habits: [(String, Int, Bool)]
}

struct LueurProvider: TimelineProvider {
    private let appGroupId = "group.com.lueur.app"
    private let payloadKey = "lueur_widget_payload"

    func placeholder(in context: Context) -> LueurEntry {
        LueurEntry(
            date: Date(),
            quoteText: "La clarte nait du premier pas pose dans le calme.",
            quoteAuthor: "Lueur",
            headline: "LUEUR DU JOUR",
            goalTitle: "Hydratation",
            goalPercent: 60,
            habits: [("Boire 500 ml d eau", 12, true), ("Lire 20 pages", 8, false)]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (LueurEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LueurEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntry() -> LueurEntry {
        let defaults = UserDefaults(suiteName: appGroupId) ?? UserDefaults.standard
        guard
            let raw = defaults.string(forKey: payloadKey),
            let data = raw.data(using: .utf8),
            let decoded = try? JSONDecoder().decode(LueurPayload.self, from: data)
        else {
            return placeholder(in: .init())
        }

        let quotes = decoded.quotes ?? []
        let idx = (decoded.currentQuoteIndex ?? 0) % max(quotes.count, 1)
        let activeQuote = quotes.isEmpty ? nil : quotes[idx]
        let mappedHabits = (decoded.habits ?? []).prefix(3).map { ($0.title, $0.streak, $0.completed) }

        return LueurEntry(
            date: Date(),
            quoteText: activeQuote?.text ?? "Chaque effort silencieux construit votre discipline.",
            quoteAuthor: activeQuote?.author ?? "Lueur",
            headline: (decoded.context?.headline ?? "Lueur").uppercased(),
            goalTitle: decoded.activeGoal?.title ?? "Objectif",
            goalPercent: decoded.activeGoal?.percent ?? 0,
            habits: Array(mappedHabits)
        )
    }
}

struct LueurQuoteWidgetView: View {
    let entry: LueurEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(entry.headline)
                .font(.caption2.bold())
                .foregroundColor(Color(red: 0.85, green: 0.47, blue: 0.27))
            Text(entry.quoteText)
                .font(.system(.subheadline, design: .serif).weight(.semibold))
                .foregroundColor(.white)
                .lineLimit(4)
            Spacer()
            Text(entry.quoteAuthor)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(14)
        .containerBackground(Color(red: 0.08, green: 0.09, blue: 0.11), for: .widget)
    }
}

struct LueurQuoteWidget: Widget {
    let kind: String = "LueurQuoteWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LueurProvider()) { entry in
            LueurQuoteWidgetView(entry: entry)
        }
        .configurationDisplayName("Lueur - Citation")
        .description("Citation contextuelle adaptee a votre humeur et au moment de la journee.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct LueurWidgetBundle: WidgetBundle {
    var body: some Widget {
        LueurQuoteWidget()
    }
}
