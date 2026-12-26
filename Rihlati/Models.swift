import Foundation

struct Lecture: Decodable, Identifiable { let id, title: String }
/// items فاضية إذا الجامعة تمنع تشغيل فيديوهاتها خارج يوتيوب.
struct Video: Decodable, Identifiable { let id, title, channel, tag, url: String; let count: Int; let items: [Lecture] }
struct Lesson: Decodable, Identifiable { let id, title, body, code: String }
struct Exercise: Decodable, Identifiable { let id, title, lang, task: String; let steps: [String]; let hint, solution, output: String }
struct Practice: Decodable, Identifiable { let name, note, url: String; var id: String { url } }

struct Question: Decodable, Identifiable {
    let id, q: String
    let options: [String]
    let why: String
    /// أول خيار بالملف هو الصحيح دايم، والشاشة تخلطهم.
    var answer: String { options[0] }
}

struct Course: Decodable, Identifiable {
    let code, name, en: String
    let units, price, summer, books, stage: Int
    let level, icon, about: String
    let prereq: [String]
    let prereqNote: String
    let videos: [Video]
    let lessons: [Lesson]
    let questions: [Question]
    let exercises: [Exercise]
    let practice: [Practice]
    var id: String { code }
}

enum Library {
    static let courses: [Course] = {
        guard let url = Bundle.main.url(forResource: "courses", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Course].self, from: data) else { return [] }
        return list
    }()
    static let stages: [Int] = Array(Set(courses.map { $0.stage })).sorted()
    static func inStage(_ s: Int) -> [Course] { courses.filter { $0.stage == s } }
    static let allQuestions: [Question] = courses.flatMap { $0.questions }
}

enum CourseStatus: String, Codable, CaseIterable, Identifiable {
    case notStarted, studying, done
    var id: String { rawValue }
    var label: String {
        switch self {
        case .notStarted: return "ما بديت"
        case .studying: return "أدرسها الحين"
        case .done: return "خلصتها"
        }
    }
}

struct MyLink: Codable, Identifiable { var id = UUID(); var title: String; var url: String }
struct ExamDate: Codable, Identifiable { var id = UUID(); var title: String; var date: Date }

struct StudyProgress: Codable {
    var lessons: Set<String> = []
    var exercises: Set<String> = []
    var best: [String: Int] = [:]
    var code: [String: String] = [:]
    var status: [String: CourseStatus] = [:]
    var mistakes: Set<String> = []
    var links: [String: [MyLink]] = [:]
    var days: Set<String> = []
    var exams: [ExamDate] = []
    var remindOn = false
    var remindDays: Set<Int> = [1, 2, 3, 4, 5]   // 1 = الأحد
    var remindHour = 20
    var remindMinute = 0
    /// اختياري لازم، عشان التقدم المحفوظ من النسخ القديمة ينقرا عادي.
    var watched: Set<String>?
}
