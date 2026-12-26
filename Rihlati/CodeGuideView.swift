import SwiftUI

struct CodeGuideView: View {
    private struct Step: Identifiable { let id: Int; let t: String; let d: String }
    private let steps = [
        Step(id: 1, t: "افهم المطلوب", d: "اكتب المدخل والناتج بمثال واحد قبل أي كود."),
        Step(id: 2, t: "اكتب الخطوات بالعربي", d: "إذا ما قدرت تشرحها بالعربي، ما راح تقدر تكتبها كود."),
        Step(id: 3, t: "حوّل كل خطوة لسطر", d: "ابدأ بأبسط نسخة تشتغل."),
        Step(id: 4, t: "شغّل بعد كل كم سطر", d: "لا تكتب 50 سطر وتشغل مرة وحدة."),
        Step(id: 5, t: "اقرأ رسالة الخطأ", d: "شوف رقم السطر أول، وبعده نوع الخطأ."),
        Step(id: 6, t: "حاول 30 دقيقة قبل ما تسأل", d: "وإذا سألت الذكاء الاصطناعي، اطلب تلميح مو حل.")
    ]
    private var coding: [Course] { Library.courses.filter { !$0.exercises.isEmpty } }

    var body: some View {
        Screen(title: "شلون أكتب الكود") {
            Card {
                Text("طريقة حل أي مسألة").font(.headline)
                ForEach(steps) { s in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("\(s.id)").font(.system(.headline, design: .monospaced)).foregroundColor(Theme.cyan)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.t).font(.subheadline.weight(.semibold))
                            Text(s.d).font(.subheadline).foregroundColor(Theme.soft)
                        }
                    }
                }
            }
            Card {
                Text("جافا على الكمبيوتر").font(.headline)
                Text("للمواد TM105 و M251: نزّل IntelliJ IDEA، سو New Project، واختر Java، ومنه ينزل لك الـ JDK.").foregroundColor(Theme.soft)
                CodeBlock(code: "public class Main {\n  public static void main(String[] args) {\n    System.out.println(\"Hello\");\n  }\n}")
                Text("اسم الملف لازم يكون نفس اسم الكلاس: Main.java").font(.footnote).foregroundColor(Theme.soft)
            }
            Card {
                Text("بايثون على الكمبيوتر").font(.headline)
                Text("للمواد M110 و TM112 و M269: نزّل بايثون من python.org مع VS Code. وبالتثبيت علّم على Add to PATH.").foregroundColor(Theme.soft)
                CodeBlock(code: "print(\"Hello\")")
                Button("موقع بايثون الرسمي") { openLink("https://www.python.org/downloads/") }.buttonStyle(GhostButton())
            }
            Card {
                Text("أخطاء بتواجهك").font(.headline)
                CodeBlock(code: "Java:   ';' expected\nPython: IndentationError\nPython: NameError\nBoth:   index out of range")
                Text("بالترتيب: ناسي فاصلة منقوطة، المسافات غلط، اسم متغير ما عرّفته، ورقم خانة أكبر من حجم القائمة.").foregroundColor(Theme.soft)
            }
            Text("تمارين الكود").font(.title3.bold()).padding(.top, 4)
            ForEach(coding) { c in
                Text(c.name).font(.subheadline.weight(.semibold)).foregroundColor(Theme.cyan)
                ForEach(c.exercises) { e in ExerciseLink(exercise: e) }
            }
        }
    }
}

struct ExerciseLink: View {
    @EnvironmentObject var store: Store
    let exercise: Exercise
    var body: some View {
        NavigationLink { ExerciseView(exercise: exercise) } label: {
            Card {
                HStack {
                    let done = store.p.exercises.contains(exercise.id)
                    Image(systemName: done ? "checkmark.circle.fill" : "terminal").foregroundColor(done ? Theme.ok : Theme.cyan)
                    Text(exercise.title).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
                    Spacer()
                    Tag(text: exercise.lang.uppercased())
                }
            }
        }.buttonStyle(.plain)
    }
}
