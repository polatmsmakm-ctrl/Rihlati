import SwiftUI

struct CourseView: View {
    enum Part: String, CaseIterable, Identifiable {
        case lessons = "الدروس", videos = "الفيديو", code = "الكود", quiz = "الكوز"
        var id: String { rawValue }
    }
    @EnvironmentObject var store: Store
    let course: Course
    @State private var part: Part

    init(course: Course, part: Part = .lessons) {
        self.course = course
        _part = State(initialValue: part)
    }

    private var statusBinding: Binding<CourseStatus> {
        Binding(get: { store.status(course) }, set: { store.p.status[course.code] = $0 })
    }

    var body: some View {
        Screen(title: course.code) {
            Card {
                Text(course.name).font(.title2.bold())
                Text(verbatim: course.en).font(.subheadline).foregroundColor(Theme.soft)
                Text(course.about).font(.body)
                HStack(spacing: 8) {
                    Tag(text: "\(course.units) وحدات")
                    Tag(text: "\(course.price) د.ك")
                    Tag(text: course.level, color: Theme.warn)
                }
                if !course.prereqNote.isEmpty {
                    Text(course.prereqNote).font(.footnote).foregroundColor(Theme.soft)
                }
                let missing = store.missingPrereq(course)
                if !missing.isEmpty {
                    Label("خلص أول: " + missing.joined(separator: "، "), systemImage: "exclamationmark.triangle")
                        .font(.footnote.weight(.semibold)).foregroundColor(Theme.warn)
                }
                Bar(value: store.progress(course))
                Picker("حالة المادة", selection: statusBinding) {
                    ForEach(CourseStatus.allCases) { Text($0.label).tag($0) }
                }.pickerStyle(.segmented)
            }
            Picker("القسم", selection: $part) {
                ForEach(Part.allCases) { Text($0.rawValue).tag($0) }
            }.pickerStyle(.segmented)

            switch part {
            case .lessons: LessonsPart(course: course)
            case .videos: VideosPart(course: course)
            case .code: CodePart(course: course)
            case .quiz: QuizPart(course: course)
            }
        }
    }
}

struct LessonsPart: View {
    @EnvironmentObject var store: Store
    let course: Course
    var body: some View {
        ForEach(course.lessons) { l in
            let done = store.p.lessons.contains(l.id)
            Card(border: done ? Theme.ok.opacity(0.45) : Theme.cyan.opacity(0.22)) {
                Text(l.title).font(.headline)
                Text(l.body).foregroundColor(Theme.soft).fixedSize(horizontal: false, vertical: true)
                if !l.code.isEmpty { CodeBlock(code: l.code) }
                Button { store.toggleLesson(l.id) } label: {
                    Label(done ? "فهمته" : "علّمه كمفهوم", systemImage: done ? "checkmark.circle.fill" : "circle")
                        .font(.subheadline.weight(.semibold)).foregroundColor(done ? Theme.ok : Theme.cyan)
                        .frame(minHeight: 44)
                }.buttonStyle(.plain)
            }
        }
    }
}

struct VideosPart: View {
    @EnvironmentObject var store: Store
    let course: Course
    @State private var title = ""
    @State private var url = ""
    @State private var bad = false
    @State private var page: PageLink?

    private var searchURL: String {
        let q = course.en + " university lecture"
        return "https://www.youtube.com/results?search_query=" + (q.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "")
    }

    var body: some View {
        Text("المحاضرات بالإنجليزي. تقدر تشغل الترجمة من زر CC داخل الفيديو.")
            .font(.footnote).foregroundColor(Theme.soft)
        ForEach(course.videos) { v in
            if let t = PlayTarget(v) {
                NavigationLink { PlayerView(t) } label: { card(v) }.buttonStyle(.plain)
            } else {
                Button { store.markToday(); page = URL(string: v.url).map(PageLink.init) } label: { card(v) }.buttonStyle(.plain)
            }
        }
        ForEach(store.p.links[course.code] ?? []) { l in
            Card {
                HStack {
                    if let t = PlayTarget(l) {
                        NavigationLink { PlayerView(t) } label: { Label(l.title, systemImage: "play.circle").frame(minHeight: 44) }
                    } else {
                        Button { openLink(l.url) } label: { Label(l.title, systemImage: "arrow.up.forward.square").frame(minHeight: 44) }
                    }
                    Spacer()
                    Button(role: .destructive) {
                        store.p.links[course.code]?.removeAll { $0.id == l.id }
                    } label: { Image(systemName: "trash").frame(width: 44, height: 44) }
                        .foregroundColor(Theme.bad).accessibilityLabel("حذف الرابط")
                }
            }
        }
        Button("ابحث بيوتيوب عن محاضرات أكثر") { openLink(searchURL) }.buttonStyle(GhostButton())
        Card {
            Text("أضف فيديو من عندك").font(.headline)
            TextField("اسم الفيديو", text: $title).modifier(FieldStyle())
            TextField("رابط يوتيوب", text: $url).modifier(FieldStyle())
                .keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
            if bad { Text("الرابط لازم يكون من يوتيوب ويبدأ بـ https").font(.footnote).foregroundColor(Theme.bad) }
            Button("أضف الرابط", action: add).buttonStyle(GhostButton())
        }
        .fullScreenCover(item: $page) { SafariPage(url: $0.url).ignoresSafeArea() }
    }

    private func card(_ v: Video) -> some View {
        let seen = v.items.filter { store.isWatched($0.id) }.count
        return Card {
            HStack(spacing: 12) {
                Image(systemName: "play.fill").font(.title3).foregroundColor(.white)
                    .frame(width: 48, height: 48).background(Color.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 5) {
                    Text(v.title).font(.headline).multilineTextAlignment(.leading)
                    Text(v.channel).font(.caption).foregroundColor(Theme.soft)
                    HStack {
                        Tag(text: v.tag)
                        if v.count > 1 { Tag(text: seen > 0 ? "شفت \(seen) من \(v.count)" : "\(v.count) محاضرة", color: Theme.soft) }
                    }
                    if v.items.isEmpty {
                        Text("الجامعة تمنع المشغل، فيفتح بصفحة يوتيوب داخل التطبيق.").font(.caption).foregroundColor(Theme.soft)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private func add() {
        let clean = url.trimmingCharacters(in: .whitespacesAndNewlines)
        let host = URL(string: clean)?.host?.lowercased() ?? ""
        guard clean.lowercased().hasPrefix("https://"),
              host == "youtu.be" || host == "youtube.com" || host.hasSuffix(".youtube.com") else { bad = true; return }
        bad = false
        store.p.links[course.code, default: []].append(MyLink(title: title.isEmpty ? "فيديو" : title, url: clean))
        title = ""; url = ""
    }
}

struct CodePart: View {
    @EnvironmentObject var store: Store
    let course: Course
    var body: some View {
        if course.exercises.isEmpty {
            Card { Text("هالمادة نظرية وما فيها كود. تدرب من المواقع تحت ومن الكوز.").foregroundColor(Theme.soft) }
        }
        ForEach(course.exercises) { e in
            let done = store.p.exercises.contains(e.id)
            NavigationLink { ExerciseView(exercise: e) } label: {
                Card(border: done ? Theme.ok.opacity(0.45) : Theme.cyan.opacity(0.22)) {
                    HStack {
                        Image(systemName: done ? "checkmark.circle.fill" : "terminal").foregroundColor(done ? Theme.ok : Theme.cyan)
                        Text(e.title).font(.headline).multilineTextAlignment(.leading)
                        Spacer()
                        Tag(text: e.lang.uppercased())
                    }
                }
            }.buttonStyle(.plain)
        }
        Text("وين أتدرب؟").font(.title3.bold()).padding(.top, 4)
        ForEach(course.practice) { s in
            Button { openLink(s.url) } label: {
                Card {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(s.name).font(.headline)
                            Text(s.note).font(.subheadline).foregroundColor(Theme.soft).multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.forward.square").foregroundColor(Theme.cyan)
                    }
                }
            }.buttonStyle(.plain)
        }
    }
}

struct ExerciseView: View {
    @EnvironmentObject var store: Store
    let exercise: Exercise
    @State private var showHint = false
    @State private var showSolution = false

    private var code: Binding<String> {
        Binding(get: { store.p.code[exercise.id] ?? "" }, set: { store.p.code[exercise.id] = $0 })
    }

    private var runner: String {
        switch exercise.lang {
        case "java": return "https://www.onlinegdb.com/online_java_compiler"
        case "python": return "https://www.onlinegdb.com/online_python_compiler"
        default: return "https://sqliteonline.com/"
        }
    }

    /// تمارين SQL تحتاج جدول، فنضيفه قبل كود الطالب.
    private var runnable: String {
        let mine = code.wrappedValue
        guard exercise.lang == "sql" else { return mine }
        return """
        CREATE TABLE students (name TEXT, grade INT, course TEXT);
        INSERT INTO students VALUES ('Ali',80,'Math'),('Sara',50,'Java'),('Omar',95,'Math');

        """ + mine
    }

    var body: some View {
        Screen(title: exercise.title) {
            Card {
                Text("المطلوب").font(.caption.weight(.semibold)).foregroundColor(Theme.cyan)
                Text(exercise.task).font(.body)
                if !exercise.output.isEmpty {
                    Text("الناتج المتوقع").font(.caption.weight(.semibold)).foregroundColor(Theme.cyan)
                    CodeBlock(code: exercise.output)
                }
            }
            Card {
                Text("شلون تكتبه").font(.headline)
                ForEach(Array(exercise.steps.enumerated()), id: \.offset) { i, s in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("\(i + 1)").font(.system(.subheadline, design: .monospaced).bold()).foregroundColor(Theme.cyan)
                        Text(s)
                    }
                }
            }
            Card {
                Text("اكتب كودك").font(.headline)
                CodeEditor(text: code).frame(height: 240).padding(8)
                    .background(Theme.codeBG, in: RoundedRectangle(cornerRadius: 11))
                Text("ينحفظ بروحه بالجهاز.").font(.footnote).foregroundColor(Theme.soft)
                Button("انسخ وافتح المشغّل") {
                    UIPasteboard.general.string = runnable
                    openLink(runner)
                }.buttonStyle(PrimaryButton()).disabled(code.wrappedValue.isEmpty).opacity(code.wrappedValue.isEmpty ? 0.5 : 1)
                Text("امسح الكود الجاهز بالموقع، والصق كودك، واضغط Run.").font(.footnote).foregroundColor(Theme.soft)
            }
            Card {
                Button(showHint ? "إخفاء التلميح" : "عطني تلميح") { showHint.toggle() }.buttonStyle(GhostButton())
                if showHint { Text(exercise.hint).foregroundColor(Theme.warn) }
                Button(showSolution ? "إخفاء الحل" : "شوف الحل (حاول أول)") { showSolution.toggle() }.buttonStyle(GhostButton())
                if showSolution { CodeBlock(code: exercise.solution) }
            }
            let done = store.p.exercises.contains(exercise.id)
            Button(done ? "محلول، ارجعه كغير محلول" : "حليته بروحي") { store.toggleExercise(exercise.id) }
                .buttonStyle(PrimaryButton())
        }
    }
}

struct QuizPart: View {
    @EnvironmentObject var store: Store
    let course: Course
    var body: some View {
        Card {
            HStack {
                Text("أفضل نتيجة").foregroundColor(Theme.soft)
                Spacer()
                Text(store.p.best[course.code].map { "\($0)%" } ?? "ما سويته للحين").font(.headline).foregroundColor(Theme.cyan)
            }
            Text("الكوز السريع 5 أسئلة وتعرف الجواب فوراً. واختبار المادة كل الأسئلة وتحت وقت، والنتيجة بالنهاية.")
                .font(.subheadline).foregroundColor(Theme.soft)
        }
        NavigationLink { QuizView(title: "كوز \(course.code)", questions: Array(course.questions.shuffled().prefix(5)), course: nil, exam: false) } label: { Text("كوز سريع") }
            .buttonStyle(GhostButton())
        NavigationLink { QuizView(title: "اختبار \(course.code)", questions: course.questions.shuffled(), course: course.code, exam: true) } label: { Text("اختبار المادة") }
            .buttonStyle(PrimaryButton())
    }
}
