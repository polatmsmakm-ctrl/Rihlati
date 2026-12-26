import SwiftUI

@main
struct RihlatiApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            StartView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar@numbers=latn"))
                .preferredColorScheme(.dark)
                .tint(Theme.cyan)
        }
    }
}

/// روابط بالقيمة، عشان الصفحة المفتوحة ما تتبدل إذا تغيرت حالة المادة.
enum Route: Hashable {
    case course(String)
    case mistakes
}

struct RouteView: View {
    @EnvironmentObject var store: Store
    let route: Route
    var body: some View {
        switch route {
        case .course(let code):
            if let c = Library.courses.first(where: { $0.code == code }) { CourseView(course: c) }
        case .mistakes:
            QuizView(title: "أخطائي", questions: Array(store.mistakeQuestions.shuffled().prefix(15)), course: nil, exam: false)
        }
    }
}

struct RootView: View {
    @State private var tab = UserDefaults.standard.integer(forKey: "startTab")
    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { JourneyView().navigationDestination(for: Route.self) { RouteView(route: $0) } }.tabItem { Label("رحلتي", systemImage: "map") }.tag(0)
            NavigationStack { CoursesView().navigationDestination(for: Route.self) { RouteView(route: $0) } }.tabItem { Label("المواد", systemImage: "books.vertical") }.tag(1)
            NavigationStack { TestsView().navigationDestination(for: Route.self) { RouteView(route: $0) } }.tabItem { Label("الاختبارات", systemImage: "checkmark.seal") }.tag(2)
            NavigationStack { CodeGuideView() }.tabItem { Label("الكود", systemImage: "chevron.left.forwardslash.chevron.right") }.tag(3)
            NavigationStack { RemindersView() }.tabItem { Label("التذكير", systemImage: "bell") }.tag(4)
        }
    }
}

struct StartView: View {
    var body: some View {
        #if DEBUG
        // للصور التجريبية فقط، وما يدخل بنسخة الـ IPA.
        if let shot = UserDefaults.standard.string(forKey: "shot"), let c = Library.courses.first(where: { $0.code == "TM105" }) {
            NavigationStack {
                switch shot {
                case "player", "land":
                    PlayerView(PlayTarget(Library.courses.first { $0.code == "M269" }!.videos[0])!)
                        .task { if shot == "land" { try? await Task.sleep(nanoseconds: 3_000_000_000); Orientation.rotate(.landscapeRight) } }
                case "mylist":
                    PlayerView(PlayTarget(MyLink(title: "قائمتي", url: "https://www.youtube.com/playlist?list=PLyzOVJj3bHQuloKGG59rS43e29ro7I57J"))!)
                case "videos": CourseView(course: c, part: .videos)
                case "code": CourseView(course: c, part: .code)
                case "quiz": QuizView(title: "كوز", questions: Array(Library.courses[0].questions.dropFirst(5)), course: nil, exam: false)
                case "exercise": ExerciseView(exercise: c.exercises[0])
                default: CourseView(course: c)
                }
            }
        } else { RootView() }
        #else
        RootView()
        #endif
    }
}
