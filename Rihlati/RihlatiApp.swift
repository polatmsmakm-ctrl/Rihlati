import SwiftUI

@main
struct RihlatiApp: App {
    @StateObject private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView()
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
