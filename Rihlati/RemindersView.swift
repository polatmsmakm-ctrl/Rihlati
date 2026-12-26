import SwiftUI
import UserNotifications
import UIKit

enum Reminders {
    static func allow() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// يمسح القديم ويعيد جدولة كل شي من الإعدادات المحفوظة.
    static func reschedule(_ p: StudyProgress) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        if p.remindOn {
            for day in p.remindDays {
                var c = DateComponents()
                c.weekday = day; c.hour = p.remindHour; c.minute = p.remindMinute
                add(center, id: "study-\(day)", title: "وقت الدراسة", body: "درس واحد وتمرين كود، وتكمل رحلتك.",
                    trigger: UNCalendarNotificationTrigger(dateMatching: c, repeats: true))
            }
        }
        // iOS يسمح بـ 64 تنبيه معلّق كحد أقصى، فناخذ أقرب 25 موعد.
        for e in p.exams.filter({ $0.date > Date() }).sorted(by: { $0.date < $1.date }).prefix(25) {
            for (tag, before, text) in [("day", 86_400.0, "باقي يوم واحد"), ("hour", 3_600.0, "باقي ساعة")] {
                let when = e.date.addingTimeInterval(-before)
                guard when > Date() else { continue }
                let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: when)
                add(center, id: "exam-\(e.id.uuidString)-\(tag)", title: e.title, body: text,
                    trigger: UNCalendarNotificationTrigger(dateMatching: c, repeats: false))
            }
        }
    }

    private static func add(_ center: UNUserNotificationCenter, id: String, title: String, body: String, trigger: UNNotificationTrigger) {
        let n = UNMutableNotificationContent()
        n.title = title; n.body = body; n.sound = .default
        center.add(UNNotificationRequest(identifier: id, content: n, trigger: trigger))
    }
}

struct RemindersView: View {
    @EnvironmentObject var store: Store
    @State private var denied = false
    @State private var title = ""
    @State private var date = Date().addingTimeInterval(86_400 * 7)
    private let names = [(1, "أحد"), (2, "إثنين"), (3, "ثلاثاء"), (4, "أربعاء"), (5, "خميس"), (6, "جمعة"), (7, "سبت")]

    private var time: Binding<Date> {
        Binding(
            get: { Calendar.current.date(bySettingHour: store.p.remindHour, minute: store.p.remindMinute, second: 0, of: Date()) ?? Date() },
            set: {
                let c = Calendar.current.dateComponents([.hour, .minute], from: $0)
                store.p.remindHour = c.hour ?? 20
                store.p.remindMinute = c.minute ?? 0
                Reminders.reschedule(store.p)
            })
    }

    private var isOn: Binding<Bool> {
        Binding(get: { store.p.remindOn }, set: { v in
            Task {
                if v {
                    let ok = await Reminders.allow()
                    denied = !ok
                    store.p.remindOn = ok
                } else { store.p.remindOn = false }
                Reminders.reschedule(store.p)
            }
        })
    }

    var body: some View {
        Screen(title: "التذكير") {
            Card {
                Toggle("ذكرني أدرس", isOn: isOn).font(.headline)
                if denied { deniedNote }
                if store.p.remindOn {
                    DatePicker("الوقت", selection: time, displayedComponents: .hourAndMinute)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
                        ForEach(names, id: \.0) { d, n in
                            let on = store.p.remindDays.contains(d)
                            Button {
                                if on { store.p.remindDays.remove(d) } else { store.p.remindDays.insert(d) }
                                Reminders.reschedule(store.p)
                            } label: {
                                Text(n).font(.subheadline.weight(.semibold))
                                    .foregroundColor(on ? Theme.deep : Theme.soft)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(on ? Theme.cyan : Theme.cyan.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                }
            }
            Card {
                Text("اختبار أو واجب").font(.headline)
                Text("ينبهك قبله بيوم، وقبله بساعة.").font(.subheadline).foregroundColor(Theme.soft)
                TextField("مثال: ميد TM105", text: $title).textFieldStyle(.roundedBorder)
                DatePicker("الموعد", selection: $date, in: Date()...)
                Button("أضف الموعد", action: addExam).buttonStyle(PrimaryButton())
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
            }
            ForEach(store.p.exams.sorted { $0.date < $1.date }) { e in
                Card(border: e.date < Date() ? Color.white.opacity(0.1) : Theme.cyan.opacity(0.35)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(e.title).font(.headline)
                            Text(e.date.formatted(date: .abbreviated, time: .shortened)).font(.subheadline).foregroundColor(Theme.soft)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            store.p.exams.removeAll { $0.id == e.id }
                            Reminders.reschedule(store.p)
                        } label: { Image(systemName: "trash").frame(width: 44, height: 44) }
                            .foregroundColor(Theme.bad).accessibilityLabel("حذف الموعد")
                    }
                }
            }
        }
    }

    private var deniedNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("الإشعارات مقفلة للتطبيق. فعّلها من الإعدادات.").font(.footnote).foregroundColor(Theme.warn)
            Button("افتح الإعدادات") { openLink(UIApplication.openSettingsURLString) }.buttonStyle(GhostButton())
        }
    }

    private func addExam() {
        let item = ExamDate(title: title.trimmingCharacters(in: .whitespaces), date: date)
        Task {
            denied = !(await Reminders.allow())
            store.p.exams.append(item)
            title = ""
            Reminders.reschedule(store.p)
        }
    }
}
