import SwiftUI

struct QuizView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let title: String
    let course: String?
    let exam: Bool

    @State private var items: [Question]
    @State private var options: [[String]]
    @State private var index = 0
    @State private var picked: [Int: String] = [:]
    @State private var finished = false
    @State private var deadline: Date

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State private var now = Date()

    /// `@State` يثبت الأسئلة عشان ما تنخلط من جديد إذا تحدثت الشاشة.
    init(title: String, questions: [Question], course: String?, exam: Bool) {
        self.title = title
        self.course = course
        self.exam = exam
        _items = State(initialValue: questions)
        _options = State(initialValue: questions.map { $0.options.shuffled() })
        _deadline = State(initialValue: Date())
    }

    private var correct: Int { items.indices.filter { picked[$0] == items[$0].answer }.count }
    private var percent: Int { items.isEmpty ? 0 : Int((Double(correct) / Double(items.count) * 100).rounded()) }
    private var left: Int { max(0, Int(deadline.timeIntervalSince(now).rounded(.up))) }

    var body: some View {
        Screen(title: title) {
            if items.isEmpty {
                Card { Text("ما في أسئلة هني.").foregroundColor(Theme.soft) }
            } else if finished { result } else { question }
        }
        .onAppear { now = Date(); if picked.isEmpty { deadline = Date().addingTimeInterval(Double(items.count * 60)) } }
        .onReceive(ticker) { t in
            guard exam, !finished, !items.isEmpty else { return }
            now = t
            if t >= deadline { finish() }
        }
    }

    @ViewBuilder private var question: some View {
        let q = items[index]
        let answered = picked[index] != nil
        HStack {
            Text("سؤال \(index + 1) من \(items.count)").font(.subheadline).foregroundColor(Theme.soft)
            Spacer()
            if exam {
                Label(String(format: "%d:%02d", left / 60, left % 60), systemImage: "timer")
                    .font(.system(.subheadline, design: .monospaced)).foregroundColor(left < 60 ? Theme.bad : Theme.cyan)
            }
        }
        Bar(value: Double(index) / Double(items.count))
        Card { Text(q.q).font(.title3.weight(.semibold)).fixedSize(horizontal: false, vertical: true) }
        ForEach(options[index], id: \.self) { o in
            Button { choose(o) } label: {
                HStack {
                    Text(o).font(.body.weight(.medium)).multilineTextAlignment(.leading)
                    Spacer()
                    if !exam && answered {
                        if o == q.answer { Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.ok) }
                        else if o == picked[index] { Image(systemName: "xmark.circle.fill").foregroundColor(Theme.bad) }
                    }
                }
                .padding(.horizontal, 15).padding(.vertical, 12).frame(minHeight: 52)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 13))
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(color(o, q), lineWidth: 1.5))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!exam && answered)
        }
        if !exam && answered {
            Card(border: picked[index] == q.answer ? Theme.ok.opacity(0.5) : Theme.bad.opacity(0.5)) {
                Text(picked[index] == q.answer ? "صح" : "غلط").font(.headline)
                    .foregroundColor(picked[index] == q.answer ? Theme.ok : Theme.bad)
                Text(q.why).foregroundColor(Theme.soft)
            }
        }
        Button(index + 1 == items.count ? "النتيجة" : "التالي") {
            if index + 1 == items.count { finish() } else { index += 1 }
        }
        .buttonStyle(PrimaryButton()).disabled(!answered).opacity(answered ? 1 : 0.45)
    }

    @ViewBuilder private var result: some View {
        Card(border: percent >= 60 ? Theme.ok : Theme.warn) {
            Text("\(percent)%").font(.system(size: 54, weight: .bold, design: .rounded))
                .foregroundColor(percent >= 60 ? Theme.ok : Theme.warn)
            Text("\(correct) صح من \(items.count)").font(.headline)
            Text(percent >= 85 ? "ممتاز، انتقل للي بعده." : percent >= 60 ? "ناجح. راجع الأخطاء تحت." : "ارجع للدروس، وعيد الاختبار باجر.")
                .foregroundColor(Theme.soft)
        }
        ForEach(items.indices.filter { picked[$0] != items[$0].answer }, id: \.self) { i in
            Card {
                Text(items[i].q).font(.headline)
                Text("جوابك: " + (picked[i] ?? "بدون جواب")).foregroundColor(Theme.bad)
                Text("الصحيح: " + items[i].answer).foregroundColor(Theme.ok)
                Text(items[i].why).font(.subheadline).foregroundColor(Theme.soft)
            }
        }
        Button("رجوع") { dismiss() }.buttonStyle(PrimaryButton())
    }

    private func color(_ o: String, _ q: Question) -> Color {
        guard let p = picked[index] else { return Theme.cyan.opacity(0.22) }
        if exam { return o == p ? Theme.cyan : Theme.cyan.opacity(0.22) }
        if o == q.answer { return Theme.ok }
        return o == p ? Theme.bad : Theme.cyan.opacity(0.22)
    }

    private func choose(_ o: String) {
        picked[index] = o
        if !exam { store.record(items[index], correct: o == items[index].answer) }
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        if exam { for i in items.indices { store.record(items[i], correct: picked[i] == items[i].answer) } }
        store.finishQuiz(course: course, percent: percent)
    }
}

struct TestsView: View {
    @EnvironmentObject var store: Store
    private var studying: [Question] {
        Library.courses.filter { store.status($0) == .studying }.flatMap { $0.questions }
    }
    var body: some View {
        Screen(title: "الاختبارات") {
            Card {
                Text("مراجعة أخطائي").font(.headline)
                Text(store.p.mistakes.isEmpty ? "ما عندك أخطاء محفوظة." : "\(store.p.mistakes.count) سؤال غلطت فيه. إذا جاوبته صح ينشال من هني.")
                    .foregroundColor(Theme.soft)
                if !store.p.mistakes.isEmpty {
                    NavigationLink(value: Route.mistakes) { Text("راجع الأخطاء") }
                        .buttonStyle(PrimaryButton())
                }
            }
            Card {
                Text("اختبار المواد اللي أدرسها").font(.headline)
                Text(studying.isEmpty ? "افتح مادة وغيّر حالتها إلى (أدرسها الحين) عشان يطلع لك." : "20 سؤال كحد أقصى، دقيقة لكل سؤال.")
                    .foregroundColor(Theme.soft)
                if !studying.isEmpty {
                    NavigationLink { QuizView(title: "اختبار الكورس", questions: Array(studying.shuffled().prefix(20)), course: nil, exam: true) } label: { Text("ابدأ") }
                        .buttonStyle(GhostButton())
                }
            }
            Card {
                Text("اختبار شامل").font(.headline)
                Text("30 سؤال من كل مواد التخصص، دقيقة لكل سؤال.").foregroundColor(Theme.soft)
                NavigationLink { QuizView(title: "الاختبار الشامل", questions: Array(Library.allQuestions.shuffled().prefix(30)), course: nil, exam: true) } label: { Text("ابدأ") }
                    .buttonStyle(GhostButton())
            }
            Text("اختبار كل مادة").font(.title3.bold()).padding(.top, 4)
            ForEach(Library.courses) { c in
                NavigationLink { QuizView(title: "اختبار \(c.code)", questions: c.questions.shuffled(), course: c.code, exam: true) } label: {
                    Card {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(c.name).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
                                Text(c.code).font(.system(.caption, design: .monospaced)).foregroundColor(Theme.cyan)
                            }
                            Spacer()
                            Text(store.p.best[c.code].map { "\($0)%" } ?? "—").font(.headline)
                                .foregroundColor((store.p.best[c.code] ?? 0) >= 60 ? Theme.ok : Theme.soft)
                        }
                    }
                }.buttonStyle(.plain)
            }
        }
    }
}
