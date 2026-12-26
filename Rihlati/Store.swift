import Foundation

@MainActor
final class Store: ObservableObject {
    private static let key = "rihlati.progress.v1"
    @Published var p: StudyProgress { didSet { save() } }

    init() {
        if let d = UserDefaults.standard.data(forKey: Self.key),
           let v = try? JSONDecoder().decode(StudyProgress.self, from: d) { p = v } else { p = StudyProgress() }
    }

    private func save() {
        if let d = try? JSONEncoder().encode(p) { UserDefaults.standard.set(d, forKey: Self.key) }
    }

    // MARK: النشاط اليومي
    private static let dayFormat: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    func markToday() { p.days.insert(Self.dayFormat.string(from: Date())) }

    var streak: Int {
        let cal = Calendar.current
        var day = Date()
        if !p.days.contains(Self.dayFormat.string(from: day)) {
            day = cal.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var n = 0
        while p.days.contains(Self.dayFormat.string(from: day)) {
            n += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return n
    }

    // MARK: التقدم
    func status(_ c: Course) -> CourseStatus { p.status[c.code] ?? .notStarted }

    func progress(_ c: Course) -> Double {
        if status(c) == .done { return 1 }
        let total = c.lessons.count + c.exercises.count + 1
        var done = c.lessons.filter { p.lessons.contains($0.id) }.count
        done += c.exercises.filter { p.exercises.contains($0.id) }.count
        if (p.best[c.code] ?? 0) >= 60 { done += 1 }
        return Double(done) / Double(total)
    }

    var unitsDone: Int { Library.courses.filter { status($0) == .done }.reduce(0) { $0 + $1.units } }
    var unitsAll: Int { Library.courses.reduce(0) { $0 + $1.units } }

    var overall: Double {
        guard unitsAll > 0 else { return 0 }
        return Library.courses.reduce(0.0) { $0 + progress($1) * Double($1.units) } / Double(unitsAll)
    }

    var currentCourse: Course? {
        Library.courses.first { status($0) == .studying } ?? Library.courses.first { status($0) == .notStarted }
    }

    func nextStep(_ c: Course) -> String {
        if let l = c.lessons.first(where: { !p.lessons.contains($0.id) }) { return "الدرس: " + l.title }
        if let e = c.exercises.first(where: { !p.exercises.contains($0.id) }) { return "تمرين كود: " + e.title }
        if (p.best[c.code] ?? 0) < 60 { return "سو الكوز وجيب 60% أو أكثر" }
        return "خلصت كل شي هني، راجع أخطاءك"
    }

    func missingPrereq(_ c: Course) -> [String] {
        c.prereq.filter { code in p.status[code] != .done }
    }

    func toggleLesson(_ id: String) {
        if p.lessons.contains(id) { p.lessons.remove(id) } else { p.lessons.insert(id); markToday() }
    }

    func isWatched(_ id: String) -> Bool { p.watched?.contains(id) ?? false }

    func setWatched(_ id: String, _ on: Bool) {
        var s = p.watched ?? []
        if on { s.insert(id) } else { s.remove(id) }
        p.watched = s
        if on { markToday() }
    }

    func toggleExercise(_ id: String) {
        if p.exercises.contains(id) { p.exercises.remove(id) } else { p.exercises.insert(id); markToday() }
    }

    func record(_ q: Question, correct: Bool) {
        if correct { p.mistakes.remove(q.id) } else { p.mistakes.insert(q.id) }
        markToday()
    }

    func finishQuiz(course: String?, percent: Int) {
        guard let c = course else { return }
        p.best[c] = max(p.best[c] ?? 0, percent)
    }

    var mistakeQuestions: [Question] { Library.allQuestions.filter { p.mistakes.contains($0.id) } }
}
