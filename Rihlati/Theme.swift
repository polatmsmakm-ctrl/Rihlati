import SwiftUI
import UIKit

enum Theme {
    static let deep = Color(red: 0.015, green: 0.05, blue: 0.16)
    static let blue = Color(red: 0.03, green: 0.17, blue: 0.42)
    static let cyan = Color(red: 0.25, green: 0.82, blue: 1.0)
    static let soft = Color(red: 0.70, green: 0.83, blue: 0.96)
    static let ok = Color(red: 0.27, green: 0.90, blue: 0.62)
    static let bad = Color(red: 1.0, green: 0.48, blue: 0.50)
    static let warn = Color(red: 1.0, green: 0.80, blue: 0.36)
    static let card = Color(red: 0.04, green: 0.13, blue: 0.31).opacity(0.88)
    static let codeBG = Color(red: 0.01, green: 0.03, blue: 0.10)
}

/// خلفية زرقاء بطابع لوحة إلكترونية: شبكة ومسارات ونقاط توصيل.
struct TechBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Theme.blue, Theme.deep, Theme.deep], startPoint: .top, endPoint: .bottom)
            Canvas { ctx, size in
                var grid = Path()
                let step: CGFloat = 32
                var x: CGFloat = 0
                while x <= size.width { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height)); x += step }
                var y: CGFloat = 0
                while y <= size.height { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y)); y += step }
                ctx.stroke(grid, with: .color(Theme.cyan.opacity(0.05)), lineWidth: 0.6)

                let traces: [[(CGFloat, CGFloat)]] = [
                    [(0, 0.12), (0.22, 0.12), (0.34, 0.18), (0.34, 0.30)],
                    [(1, 0.08), (0.80, 0.08), (0.68, 0.14), (0.68, 0.24), (0.56, 0.30)],
                    [(1, 0.42), (0.86, 0.42), (0.74, 0.48), (0.74, 0.62)],
                    [(0, 0.55), (0.14, 0.55), (0.26, 0.61), (0.26, 0.78)],
                    [(0.5, 1), (0.5, 0.88), (0.62, 0.82), (0.88, 0.82)],
                    [(0, 0.90), (0.18, 0.90), (0.30, 0.96)]
                ]
                for t in traces {
                    var path = Path()
                    for (i, pt) in t.enumerated() {
                        let q = CGPoint(x: pt.0 * size.width, y: pt.1 * size.height)
                        if i == 0 { path.move(to: q) } else { path.addLine(to: q) }
                    }
                    ctx.stroke(path, with: .color(Theme.cyan.opacity(0.20)), lineWidth: 1.4)
                    if let last = t.last {
                        let c = CGPoint(x: last.0 * size.width, y: last.1 * size.height)
                        let r = CGRect(x: c.x - 4, y: c.y - 4, width: 8, height: 8)
                        ctx.fill(Path(ellipseIn: r), with: .color(Theme.cyan.opacity(0.40)))
                        ctx.stroke(Path(ellipseIn: r.insetBy(dx: -4, dy: -4)), with: .color(Theme.cyan.opacity(0.18)), lineWidth: 1)
                    }
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct Card<Content: View>: View {
    var border: Color = Theme.cyan.opacity(0.22)
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(border, lineWidth: 1))
    }
}

struct Screen<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) { content }
                .padding(16)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
        }
        .background(TechBackground())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.deep, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .foregroundColor(.white)
    }
}

struct Bar: View {
    let value: Double
    var body: some View {
        ProgressView(value: min(max(value, 0), 1))
            .tint(value >= 1 ? Theme.ok : Theme.cyan)
            .accessibilityLabel("التقدم")
    }
}

struct Tag: View {
    let text: String
    var color: Color = Theme.cyan
    var body: some View {
        Text(text).font(.caption.weight(.semibold)).foregroundColor(color)
            .padding(.horizontal, 9).padding(.vertical, 4)
            .background(color.opacity(0.14), in: Capsule())
    }
}

struct PrimaryButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline).foregroundColor(Theme.deep)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Theme.cyan.opacity(configuration.isPressed ? 0.7 : 1), in: RoundedRectangle(cornerRadius: 13))
    }
}

struct GhostButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold)).foregroundColor(Theme.cyan)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(Theme.cyan.opacity(configuration.isPressed ? 0.22 : 0.10), in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(Theme.cyan.opacity(0.35), lineWidth: 1))
    }
}

struct FieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content.textFieldStyle(.plain).padding(.horizontal, 12).frame(minHeight: 46)
            .background(Theme.cyan.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.cyan.opacity(0.3), lineWidth: 1))
    }
}

struct CodeBlock: View {
    let code: String
    @State private var copied = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                Text(verbatim: code)
                    .font(.system(.footnote, design: .monospaced))
                    .foregroundColor(Theme.soft)
                    .multilineTextAlignment(.leading)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: true, vertical: true)
            }
            Button {
                UIPasteboard.general.string = code
                copied = true
            } label: {
                Label(copied ? "انتسخ" : "نسخ", systemImage: copied ? "checkmark" : "doc.on.doc")
                    .font(.caption.weight(.semibold)).foregroundColor(Theme.cyan)
                    .frame(minHeight: 32)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.codeBG, in: RoundedRectangle(cornerRadius: 11))
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// محرر كود من اليسار لليمين، وبدون علامات اقتباس ذكية تخرب الكود.
struct CodeEditor: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> UITextView {
        let v = UITextView()
        v.delegate = context.coordinator
        v.font = UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        v.backgroundColor = .clear
        v.textColor = .white
        v.tintColor = UIColor(Theme.cyan)
        v.autocorrectionType = .no
        v.autocapitalizationType = .none
        v.spellCheckingType = .no
        v.smartQuotesType = .no
        v.smartDashesType = .no
        v.smartInsertDeleteType = .no
        v.keyboardType = .asciiCapable
        v.keyboardAppearance = .dark
        v.semanticContentAttribute = .forceLeftToRight
        v.textAlignment = .left
        v.accessibilityLabel = "محرر الكود"
        let bar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 320, height: 44))
        bar.items = [
            UIBarButtonItem(title: "Tab", style: .plain, target: context.coordinator, action: #selector(Coordinator.tab)),
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "تم", style: .done, target: context.coordinator, action: #selector(Coordinator.close))
        ]
        v.inputAccessoryView = bar
        context.coordinator.view = v
        return v
    }

    func updateUIView(_ v: UITextView, context: Context) {
        context.coordinator.parent = self
        if v.text != text { v.text = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: CodeEditor
        weak var view: UITextView?
        init(_ p: CodeEditor) { parent = p }
        func textViewDidChange(_ textView: UITextView) { parent.text = textView.text }
        @objc func tab() { view?.insertText("    ") }
        @objc func close() { view?.resignFirstResponder() }
    }
}

@MainActor
func openLink(_ s: String) {
    if let u = URL(string: s) { UIApplication.shared.open(u) }
}
