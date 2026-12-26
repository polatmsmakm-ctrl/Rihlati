import SwiftUI

struct JourneyView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        Screen(title: "رحلتي بعلوم الكمبيوتر") {
            Card {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(Int((store.overall * 100).rounded()))%")
                        .font(.system(size: 44, weight: .bold, design: .rounded)).foregroundColor(Theme.cyan)
                    Text("من الرحلة").foregroundColor(Theme.soft)
                    Spacer()
                    Label("\(store.streak) يوم", systemImage: "flame.fill")
                        .font(.subheadline.weight(.semibold)).foregroundColor(Theme.warn)
                        .accessibilityLabel("أيام متتالية: \(store.streak)")
                }
                Bar(value: store.overall)
                Text("خلصت \(store.unitsDone) من \(store.unitsAll) وحدة تخصص")
                    .font(.subheadline).foregroundColor(Theme.soft)
            }

            if let c = store.currentCourse {
                NavigationLink(value: Route.course(c.code)) {
                    Card(border: Theme.cyan.opacity(0.6)) {
                        Text("كمّل من هني").font(.caption.weight(.semibold)).foregroundColor(Theme.cyan)
                        Text(c.name).font(.title3.bold()).multilineTextAlignment(.leading)
                        Text(store.nextStep(c)).font(.subheadline).foregroundColor(Theme.soft).multilineTextAlignment(.leading)
                    }
                }.buttonStyle(.plain)
            }

            Text("خطة الكورسات").font(.title2.bold()).padding(.top, 6)
            Text("ترتيب مقترح لمواد التخصص بس. أكده مع المرشد، وزيد عليه الإنجليزي ومتطلبات الجامعة.")
                .font(.subheadline).foregroundColor(Theme.soft)

            ForEach(Library.stages, id: \.self) { s in StageCard(stage: s) }
        }
    }
}

struct StageCard: View {
    @EnvironmentObject var store: Store
    let stage: Int
    var body: some View {
        let list = Library.inStage(stage)
        let units = list.reduce(0) { $0 + $1.units }
        let cost = list.reduce(0) { $0 + $1.price + $1.books }
        Card {
            HStack {
                Text("الكورس \(stage)").font(.headline)
                Spacer()
                Text("\(units) \(units <= 10 ? "وحدات" : "وحدة") · \(cost) د.ك مع الكتب").font(.caption).foregroundColor(Theme.soft)
            }
            ForEach(list) { c in
                NavigationLink(value: Route.course(c.code)) { CourseRow(course: c) }.buttonStyle(.plain)
            }
        }
    }
}

struct CourseRow: View {
    @EnvironmentObject var store: Store
    let course: Course
    var body: some View {
        let done = store.status(course) == .done
        HStack(spacing: 12) {
            Image(systemName: done ? "checkmark" : course.icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(done ? Theme.ok : Theme.cyan)
                .frame(width: 42, height: 42)
                .background((done ? Theme.ok : Theme.cyan).opacity(0.13), in: RoundedRectangle(cornerRadius: 11))
            VStack(alignment: .leading, spacing: 5) {
                Text(course.name).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
                HStack(spacing: 8) {
                    Text(course.code).font(.system(.caption, design: .monospaced)).foregroundColor(Theme.cyan)
                    Text(course.level).font(.caption).foregroundColor(Theme.soft)
                }
                Bar(value: store.progress(course))
            }
            Image(systemName: "chevron.forward").font(.caption).foregroundColor(Theme.soft)
        }
        .frame(minHeight: 54)
        .contentShape(Rectangle())
    }
}

struct CoursesView: View {
    @EnvironmentObject var store: Store
    @State private var filter: CourseStatus?
    var body: some View {
        Screen(title: "مواد التخصص") {
            Picker("الحالة", selection: $filter) {
                Text("الكل").tag(CourseStatus?.none)
                ForEach(CourseStatus.allCases) { s in Text(s.label).tag(CourseStatus?.some(s)) }
            }.pickerStyle(.segmented)
            let list = Library.courses.filter { filter == nil || store.status($0) == filter }
            if list.isEmpty {
                Card { Text("ما في مواد هني للحين. غيّر حالة المادة من داخلها.").foregroundColor(Theme.soft) }
            }
            ForEach(list) { c in
                NavigationLink(value: Route.course(c.code)) { Card { CourseRow(course: c) } }.buttonStyle(.plain)
            }
        }
    }
}
