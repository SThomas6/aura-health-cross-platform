import SwiftUI

/// Markdown renderer for AI-generated summaries. Handles:
/// - `# H1`, `## H2`, `### H3` headings
/// - Bullet lists (`- item`, `* item`) with hanging indent
/// - Numbered lists (`1. item`)
/// - Inline `**bold**` and `*italic*` (delegated to `AttributedString`)
/// - Blank-line paragraph breaks
/// - Block quotes (`> ...`) with leading bar + secondary tint
///
/// Replaces SwiftUI's bare `Text(.init(markdown))` which only handles
/// inline styling. We avoid pulling in a heavy markdown library because
/// AI summaries follow a constrained subset.
struct MarkdownContentView: View {
    let markdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                blockView(block)
            }
        }
    }

    // MARK: Block model

    private enum Block {
        case heading(level: Int, text: String)
        case paragraph(AttributedString)
        case bullet([AttributedString])
        case numbered([AttributedString])
        case quote(AttributedString)
    }

    private var blocks: [Block] {
        var out: [Block] = []
        var bullets: [AttributedString] = []
        var numbered: [AttributedString] = []
        var paragraph: [String] = []

        func flushBullets() {
            if !bullets.isEmpty {
                out.append(.bullet(bullets))
                bullets = []
            }
        }
        func flushNumbered() {
            if !numbered.isEmpty {
                out.append(.numbered(numbered))
                numbered = []
            }
        }
        func flushParagraph() {
            if !paragraph.isEmpty {
                let joined = paragraph.joined(separator: " ")
                out.append(.paragraph(attributed(joined)))
                paragraph = []
            }
        }

        for raw in markdown.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                flushBullets(); flushNumbered(); flushParagraph()
                continue
            }
            if line.hasPrefix("### ") {
                flushBullets(); flushNumbered(); flushParagraph()
                out.append(.heading(level: 3, text: String(line.dropFirst(4))))
            } else if line.hasPrefix("## ") {
                flushBullets(); flushNumbered(); flushParagraph()
                out.append(.heading(level: 2, text: String(line.dropFirst(3))))
            } else if line.hasPrefix("# ") {
                flushBullets(); flushNumbered(); flushParagraph()
                out.append(.heading(level: 1, text: String(line.dropFirst(2))))
            } else if line.hasPrefix("> ") {
                flushBullets(); flushNumbered(); flushParagraph()
                out.append(.quote(attributed(String(line.dropFirst(2)))))
            } else if line.hasPrefix("- ") || line.hasPrefix("* ") {
                flushNumbered(); flushParagraph()
                bullets.append(attributed(String(line.dropFirst(2))))
            } else if let dot = line.firstIndex(of: "."),
                      let _ = Int(line[line.startIndex..<dot]),
                      line.index(after: dot) < line.endIndex,
                      line[line.index(after: dot)] == " " {
                flushBullets(); flushParagraph()
                let body = String(line[line.index(dot, offsetBy: 2)...])
                numbered.append(attributed(body))
            } else {
                flushBullets(); flushNumbered()
                paragraph.append(line)
            }
        }
        flushBullets(); flushNumbered(); flushParagraph()
        return out
    }

    private func attributed(_ s: String) -> AttributedString {
        // SwiftUI's built-in markdown attributed init handles **bold** + *italic*
        // + [links](url) inline.
        (try? AttributedString(markdown: s)) ?? AttributedString(s)
    }

    // MARK: Block rendering

    @ViewBuilder
    private func blockView(_ block: Block) -> some View {
        switch block {
        case .heading(let level, let text):
            Text(text)
                .font(headingFont(level: level))
                .foregroundStyle(AuraPalette.onSurface)
                .padding(.top, level == 1 ? 8 : 4)
        case .paragraph(let attr):
            Text(attr)
                .font(AuraType.body)
                .foregroundStyle(AuraPalette.onSurface)
                .fixedSize(horizontal: false, vertical: true)
        case .bullet(let items):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•")
                            .font(AuraType.body.weight(.semibold))
                            .foregroundStyle(AuraPalette.primary)
                        Text(item)
                            .font(AuraType.body)
                            .foregroundStyle(AuraPalette.onSurface)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        case .numbered(let items):
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(i + 1).")
                            .font(AuraType.body.weight(.semibold))
                            .foregroundStyle(AuraPalette.primary)
                            .monospacedDigit()
                        Text(item)
                            .font(AuraType.body)
                            .foregroundStyle(AuraPalette.onSurface)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        case .quote(let attr):
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(AuraPalette.primary)
                    .frame(width: 3)
                Text(attr)
                    .font(AuraType.body.italic())
                    .foregroundStyle(AuraPalette.onSurfaceVariant)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func headingFont(level: Int) -> Font {
        switch level {
        case 1: return AuraType.title2
        case 2: return AuraType.title3
        default: return AuraType.headline
        }
    }
}

#Preview {
    ScrollView {
        MarkdownContentView(markdown: """
        ## Summary

        Across the last 14 days, **3 of your 5 symptom episodes** are migraines or tension headaches. The pattern shows:

        - Episodes consistently follow nights with **less than 6 hours of sleep**.
        - Severity is higher on days with *lower barometric pressure*.
        - Stress tags appear on every migraine entry.

        ## Suggested next steps

        1. Track sleep duration alongside symptoms for two more weeks.
        2. Consider discussing the pressure-sensitivity pattern with your GP at your next visit.
        3. Continue logging context tags — they're producing useful signal.

        > This is informational only and does not replace medical advice.
        """)
        .padding()
    }
    .background(AuraPalette.background)
}
