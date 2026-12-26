# -*- coding: utf-8 -*-
# أول خيار في كل سؤال هو الصحيح، والتطبيق يخلط الترتيب.
def pl(title, channel, count, list_id, first, tag="شرح"):
    return dict(title=title, channel=channel, count=count, tag=tag,
                url=f"https://www.youtube.com/watch?v={first}&list={list_id}")
def vid(title, channel, v, tag="شرح"):
    return dict(title=title, channel=channel, count=1, tag=tag, url=f"https://www.youtube.com/watch?v={v}")
def L(title, body, code=""): return dict(title=title, body=body, code=code)
def Q(q, *opts, why): return dict(q=q, options=list(opts), why=why)
def E(title, lang, task, steps, hint, solution, output=""):
    return dict(title=title, lang=lang, task=task, steps=steps, hint=hint, solution=solution.strip("\n"), output=output)
def P(name, note, url): return dict(name=name, note=note, url=url)

W3PY=P("W3Schools بايثون","تمارين قصيرة مرتبة حسب الموضوع","https://www.w3schools.com/python/python_exercises.asp")
W3JV=P("W3Schools جافا","تمارين جافا من الصفر","https://www.w3schools.com/java/java_exercises.asp")
CBAT=P("CodingBat جافا","مسائل صغيرة ويصححها لك فوراً","https://codingbat.com/java")
TUTOR=P("Python Tutor","يوريك الكود يشتغل خطوة بخطوة","https://pythontutor.com/")
GDBJ=P("OnlineGDB جافا","شغّل كود جافا من الآيفون","https://www.onlinegdb.com/online_java_compiler")
VISU=P("VisuAlgo","شوف الخوارزميات بالحركة","https://visualgo.net/en")
KHAN=P("أكاديمية خان: الجبر","دروس وتمارين بالعربي","https://ar.khanacademy.org/math/algebra")
SQLB=P("SQLBolt","تعلم SQL بتمارين داخل المتصفح","https://sqlbolt.com/")
GURU=P("Refactoring Guru","أنماط التصميم بالرسوم","https://refactoring.guru/design-patterns")
GITB=P("Learn Git Branching","تدرب على Git كأنه لعبة","https://learngitbranching.js.org/")

A = []
A.append(dict(code="MT101", name="رياضيات عامة", en="General Mathematics", units=3, price=75, summer=113, books=13, stage=1, level="سهلة", icon="function",
 about="أساس الجبر: المعادلات والدوال والأسس. إذا ضبطتها ترتاح بكل مواد الرياضيات اللي بعدها.",
 prereq=[], prereqNote="اسأل المرشد عن المتطلب السابق",
 videos=[pl("شرح MT101 كامل","Adel Emam",18,"PLV8b9no1WxjBu1xCx8FA48MfQ670e9ou4","yYBOpU9cano"),
  pl("MT101 كورس الصيفي","Mr.Obada",15,"PLYRY_HyNy8duV1tv7cSRod3aUVRxROfN1","wY5dgA_vwMg"),
  pl("مراجعة نصفية MT101","مبادرة رفاد AOU",22,"PLDCYZV6lURvU","HlWpxA7Ie3M","مراجعة")],
 lessons=[
  L("الأسس والجذور","عند ضرب أساسين متشابهين نجمع الأسس، وعند القسمة نطرحها. الأس الكسري يعني جذر.","x^2 · x^3 = x^5\nx^5 ÷ x^2 = x^3\nx^(1/2) = √x"),
  L("التحليل إلى عوامل","ابدأ دايم بالعامل المشترك، وبعده فرق المربعين أو المقدار الثلاثي.","x² - 9 = (x-3)(x+3)\nx² + 5x + 6 = (x+2)(x+3)"),
  L("المعادلة التربيعية","تنحل بالتحليل أو بالقانون العام. المميز b²-4ac يقولك كم حل حقيقي عندك.","x = (-b ± √(b²-4ac)) / 2a"),
  L("المتباينات","نفس حل المعادلة، بس إذا ضربت أو قسمت على رقم سالب اقلب إشارة المتباينة.","-2x < 6  →  x > -3"),
  L("الدوال واللوغاريتمات","الدالة تعطي مخرج واحد لكل مدخل. واللوغاريتم هو عكس الأس.","log₂(8) = 3  لأن  2³ = 8")],
 questions=[
  Q("كم ناتج x² · x³ ؟","x⁵","x⁶","2x⁵","x",why="الأساس نفسه، فنجمع الأسس: 2+3=5."),
  Q("حل المعادلة 3x + 6 = 0 هو:","x = -2","x = 2","x = -3","x = 6",why="3x = -6، ونقسم على 3."),
  Q("تحليل x² - 16 هو:","(x-4)(x+4)","(x-4)²","(x-8)(x+2)","(x+4)²",why="فرق بين مربعين."),
  Q("حلول x² - 5x + 6 = 0:","2 و 3","-2 و -3","1 و 6","-1 و 6",why="رقمين ضربهم 6 وجمعهم 5: هم 2 و3."),
  Q("إذا كان المميز b²-4ac سالب، فالمعادلة:","ما لها حلول حقيقية","لها حل حقيقي واحد","لها حلين حقيقيين","لها عدد لا نهائي من الحلول",why="ما نقدر ناخذ جذر حقيقي لرقم سالب."),
  Q("حل -2x < 6 هو:","x > -3","x < -3","x > 3","x < 3",why="قسمنا على سالب، فانقلبت الإشارة."),
  Q("كم قيمة log₁₀(1000) ؟","3","10","100","30",why="10³ = 1000."),
  Q("إذا f(x)=2x+1، فـ f(3) تساوي:","7","6","9","5",why="2×3+1 = 7."),
  Q("مجال الدالة f(x)=1/(x-4) هو:","كل الأعداد ما عدا 4","كل الأعداد ما عدا 0","الأعداد الأكبر من 4","كل الأعداد بدون استثناء",why="المقام ما يصير صفر، يعني x ≠ 4."),
  Q("ميل الخط المار بـ (1,2) و (3,8) هو:","3","6","2","1/3",why="(8-2)/(3-1) = 3.")],
 exercises=[], practice=[KHAN]))

A.append(dict(code="TM105", name="مقدمة في البرمجة", en="Introduction to Programming", units=4, price=100, summer=150, books=47, stage=1, level="متوسطة", icon="chevron.left.forwardslash.chevron.right",
 about="أول مادة برمجة لك، ولغتها جافا: متغيرات، شروط، تكرار، دوال ومصفوفات.",
 prereq=[], prereqNote="المتطلب السابق: EL111 (إنجليزي)",
 videos=[pl("شرح TM105 كامل","Raven",22,"PLOEO7_ZLDZqbCQYT5wLYw0KDCePklWJUH","OibHyeg25hM"),
  pl("حل أسئلة العملي PLT","بلال شهابات",6,"PLGsUcwQtjt4r0snbmdeh90i80G4nULjHJ","HZDAJdwocRI","تدريب"),
  pl("مراجعة نهائية TM105","مبادرة رفاد AOU",21,"PLZj2jCuwlL8g","bfQ4Il0JkPM","مراجعة")],
 lessons=[
  L("أول برنامج جافا","كل برنامج جافا داخل class، ويبدأ من main. وكل أمر ينتهي بفاصلة منقوطة.","public class Main {\n  public static void main(String[] args) {\n    System.out.println(\"Hello\");\n  }\n}"),
  L("المتغيرات والأنواع","int للأعداد الصحيحة، double للكسور، boolean لصح وخطأ، String للنص.","int age = 20;\ndouble price = 2.5;\nString name = \"Ali\";"),
  L("الإدخال من المستخدم","نستخدم Scanner. nextInt للعدد وnextLine للسطر.","import java.util.Scanner;\nScanner in = new Scanner(System.in);\nint x = in.nextInt();"),
  L("الشروط","if تنفذ إذا تحقق الشرط، وelse إذا لا. للمقارنة نكتب == مو =.","if (grade >= 60) {\n  System.out.println(\"Pass\");\n} else {\n  System.out.println(\"Fail\");\n}"),
  L("التكرار","for إذا تعرف عدد المرات، وwhile إذا يعتمد على شرط.","for (int i = 1; i <= 5; i++) {\n  System.out.println(i);\n}"),
  L("الدوال (Methods)","الدالة تاخذ مدخلات وترجع ناتج، وتخليك ما تكرر الكود.","static int add(int a, int b) {\n  return a + b;\n}"),
  L("المصفوفات","قائمة بحجم ثابت، وأول خانة رقمها 0.","int[] a = {4, 7, 9};\nSystem.out.println(a[0]);      // 4\nSystem.out.println(a.length);  // 3")],
 questions=[
  Q("من وين يبدأ تنفيذ برنامج جافا؟","من الدالة main","من أول import","من آخر class","من أول متغير",why="JVM تدور على main وتبدأ منها."),
  Q("أي نوع يناسب تخزين 3.75 ؟","double","int","boolean","char",why="double للأعداد العشرية."),
  Q("كم ناتج 7 / 2 بجافا إذا الاثنين int ؟","3","3.5","4","خطأ في الترجمة",why="قسمة int على int تحذف الكسر."),
  Q("كم ناتج 7 % 2 ؟","1","3","0","3.5",why="% تعطي باقي القسمة."),
  Q("شنو الفرق بين = و == ؟","= للإسناد و == للمقارنة","= للمقارنة و == للإسناد","الاثنين للمقارنة","الاثنين للإسناد",why="= تحط قيمة، و == تسأل هل متساويين."),
  Q("كم مرة تطبع: for (int i=0; i<5; i++) ؟","5 مرات","4 مرات","6 مرات","ما تطبع شي",why="i تاخذ 0 و1 و2 و3 و4."),
  Q("رقم أول خانة بالمصفوفة:","0","1","-1","يعتمد على حجمها",why="العد يبدأ من صفر."),
  Q("إذا a.length = 4، آخر خانة هي:","a[3]","a[4]","a[5]","a[1]",why="آخر رقم هو length - 1."),
  Q("الدالة اللي ما ترجع شي نكتب نوعها:","void","null","int","empty",why="void يعني بدون ناتج."),
  Q("للمقارنة بين نصين s1 و s2 الصح نكتب:","s1.equals(s2)","s1 == s2","s1 = s2","compare s1 s2",why="== تقارن المرجع مو المحتوى."),
  Q("أي حلقة تنفذ مرة وحدة على الأقل؟","do-while","while","for","for-each",why="تنفذ أول وبعدها تفحص الشرط.")],
 exercises=[
  E("زوجي أو فردي","java","اكتب برنامج يفحص الرقم 14 ويطبع Even إذا زوجي، وOdd إذا فردي.",["عرّف متغير int قيمته 14","استخدم % 2 عشان تعرف الباقي","إذا الباقي 0 اطبع Even، غير جذي Odd"],"الزوجي باقي قسمته على 2 يساوي 0.","""
public class Main {
  public static void main(String[] args) {
    int n = 14;
    if (n % 2 == 0) {
      System.out.println("Even");
    } else {
      System.out.println("Odd");
    }
  }
}""","Even"),
  E("مجموع الأعداد من 1 إلى 10","java","استخدم حلقة for وجمّع الأعداد من 1 إلى 10 واطبع المجموع.",["عرّف sum = 0 قبل الحلقة","لف من 1 إلى 10","زيد i على sum كل لفة","اطبع sum بعد الحلقة"],"لا تعرّف sum داخل الحلقة، بيرجع صفر كل مرة.","""
public class Main {
  public static void main(String[] args) {
    int sum = 0;
    for (int i = 1; i <= 10; i++) {
      sum += i;
    }
    System.out.println(sum);
  }
}""","55"),
  E("أكبر رقم بالمصفوفة","java","عندك {4, 19, 7, 12}. اكتب دالة max ترجع أكبر رقم، واطبعه.",["اعتبر أول رقم هو الأكبر","لف على الباقي","إذا لقيت أكبر منه، بدّله","ارجع الناتج"],"ابدأ من a[0] مو من 0، عشان تشتغل مع الأرقام السالبة.","""
public class Main {
  static int max(int[] a) {
    int m = a[0];
    for (int i = 1; i < a.length; i++) {
      if (a[i] > m) m = a[i];
    }
    return m;
  }
  public static void main(String[] args) {
    int[] a = {4, 19, 7, 12};
    System.out.println(max(a));
  }
}""","19"),
  E("اقلب الكلمة","java","اطبع كلمة Kuwait بالمقلوب.",["عرّف نص فاضي للناتج","لف من آخر حرف إلى الأول","زيد كل حرف على الناتج"],"آخر حرف مكانه length() - 1، وتجيبه بـ charAt.","""
public class Main {
  public static void main(String[] args) {
    String s = "Kuwait";
    String r = "";
    for (int i = s.length() - 1; i >= 0; i--) {
      r += s.charAt(i);
    }
    System.out.println(r);
  }
}""","tiawuK")],
 practice=[W3JV,CBAT,GDBJ,TUTOR]))

A.append(dict(code="M110", name="البرمجة بلغة البايثون", en="Python Programming", units=8, price=200, summer=300, books=18, stage=2, level="متوسطة", icon="terminal",
 about="التفكير الحسابي والخوارزميات، وبعدها تطبيقها بالبايثون: قوائم، قواميس، دوال وملفات.",
 prereq=[], prereqNote="المتطلب السابق: EL111 (إنجليزي)",
 videos=[pl("شرح M110 كامل","Youssef Shalaby",23,"PLXHaJTgp94Lm-dXMzVhqotWdsZz7qLNOm","8FNoDY2rg3g"),
  pl("M110 المنهج الحديث","أيمن متولي",23,"PLypVrIK5pYz3_hs7kRMe-gc3S85OIEvtO","RK-Rn3a888Y"),
  dict(title="Mastering Python من الصفر",channel="Elzero Web School",count=0,tag="تأسيس",url="https://www.youtube.com/playlist?list=PLDoPjvoNmBAyE_gei5d18qkfIe-Z8mocs"),
  pl("مراجعة نهائية M110","مبادرة رفاد AOU",22,"PLIjkbUyd1yxk","ROX8r5ZSNoQ","مراجعة")],
 lessons=[
  L("الخوارزمية قبل الكود","اكتب الخطوات بالعربي أو Pseudocode أو Flowchart، وبعدها حوّلها لكود. نص الحل هني.","1. اقرأ الدرجة\n2. إذا >= 60 اطبع ناجح\n3. غير جذي اطبع راسب"),
  L("المتغيرات والإدخال","بايثون يعرف النوع بروحه. input ترجع نص دايم، فحوّلها بـ int إذا تبي رقم.","name = input(\"Name: \")\nage = int(input(\"Age: \"))\nprint(name, age + 1)"),
  L("الشروط والمسافات","بايثون ما فيه أقواس { }، المسافات (indentation) هي اللي تحدد البلوك.","if age >= 18:\n    print(\"Adult\")\nelif age >= 13:\n    print(\"Teen\")\nelse:\n    print(\"Child\")"),
  L("التكرار","range(5) تعطي 0 إلى 4. وتقدر تلف على القائمة مباشرة.","for i in range(5):\n    print(i)\n\nfor name in [\"Ali\", \"Sara\"]:\n    print(name)"),
  L("القوائم والقواميس","القائمة مرتبة ونوصلها بالرقم، والقاموس نوصله بالمفتاح.","grades = [90, 75, 60]\ngrades.append(88)\n\nphone = {\"Ali\": 555}\nprint(phone[\"Ali\"])"),
  L("الدوال","عرّفها بـ def، وارجع الناتج بـ return.","def average(nums):\n    return sum(nums) / len(nums)"),
  L("الملفات","استخدم with عشان يتسكر الملف بروحه.","with open(\"notes.txt\") as f:\n    for line in f:\n        print(line.strip())")],
 questions=[
  Q("شنو نوع الناتج من input() ؟","نص str","عدد int","عشري float","قائمة list",why="دايم نص، وتحوله إنت."),
  Q("شنو يطبع: print(list(range(3))) ؟","[0, 1, 2]","[1, 2, 3]","[0, 1, 2, 3]","[3]",why="range توقف قبل الرقم."),
  Q("كيف يعرف بايثون بداية ونهاية البلوك؟","بالمسافات قبل السطر","بالأقواس { }","بالفاصلة المنقوطة","بكلمة end",why="المسافات جزء من اللغة."),
  Q("شنو ناتج 7 // 2 ؟","3","3.5","1","4",why="// قسمة تحذف الكسر."),
  Q("كيف تضيف عنصر آخر القائمة a ؟","a.append(5)","a.add(5)","a.push(5)","a.insert(5)",why="append تضيف بالآخر."),
  Q("إذا a=[10,20,30]، فـ a[-1] تساوي:","30","10","خطأ","20",why="السالب يعد من الآخر."),
  Q("أي وحدة تتخزن كـ مفتاح: قيمة ؟","القاموس dict","القائمة list","المجموعة set","النص str",why="القاموس يربط مفتاح بقيمة."),
  Q("الفرق بين list و tuple :","tuple ما تتعدل بعد إنشائها","list ما تتعدل بعد إنشائها","tuple تقبل الأرقام فقط","ما في فرق بينهم",why="tuple ثابتة immutable."),
  Q("دالة بدون return ترجع:","None","0","نص فاضي","خطأ",why="القيمة الافتراضية None."),
  Q("شنو يطبع: print(\"5\" + \"3\") ؟","53","8","خطأ","5 3",why="هذي نصوص، فالجمع يلصقهم."),
  Q("break داخل الحلقة:","توقف الحلقة كلها","تتخطى اللفة الحالية","تعيد الحلقة من أول","توقف البرنامج كله",why="اللي تتخطى لفة وحدة هي continue.")],
 exercises=[
  E("معدل الدرجات","python","عندك [90, 75, 60, 95]. اكتب دالة average واطبع المعدل.",["عرّف دالة تاخذ قائمة","استخدم sum و len","ارجع الناتج واطبعه"],"المعدل = المجموع ÷ العدد.","""
def average(nums):
    return sum(nums) / len(nums)

print(average([90, 75, 60, 95]))""","80.0"),
  E("عد الحروف","python","عد كم مرة يتكرر كل حرف بكلمة banana، وخزنهم بقاموس.",["ابدأ بقاموس فاضي","لف على الحروف","زيد 1 على عداد كل حرف"],"count.get(ch, 0) ترجع 0 إذا الحرف مو موجود.","""
count = {}
for ch in "banana":
    count[ch] = count.get(ch, 0) + 1
print(count)""","{'b': 1, 'a': 3, 'n': 2}"),
  E("FizzBuzz","python","من 1 إلى 15: مضاعفات 3 اطبع Fizz، ومضاعفات 5 اطبع Buzz، ومضاعفات الاثنين FizzBuzz. اطبعهم بسطر واحد.",["ابدأ بفحص 15 أول","بعدها 3 وبعدها 5","غير جذي اطبع الرقم"],"إذا فحصت 3 قبل 15 ما راح توصل لـ FizzBuzz.","""
out = []
for i in range(1, 16):
    if i % 15 == 0:
        out.append("FizzBuzz")
    elif i % 3 == 0:
        out.append("Fizz")
    elif i % 5 == 0:
        out.append("Buzz")
    else:
        out.append(str(i))
print(" ".join(out))""","1 2 Fizz 4 Buzz Fizz 7 8 Fizz Buzz 11 Fizz 13 14 FizzBuzz"),
  E("هل العدد أولي؟","python","اكتب دالة is_prime، واطبع كل الأعداد الأولية تحت 20.",["أي رقم أقل من 2 مو أولي","جرب القسمة من 2 إلى جذر الرقم","إذا انقسم، ارجع False"],"ما تحتاج تجرب أكبر من الجذر.","""
def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True

print([n for n in range(20) if is_prime(n)])""","[2, 3, 5, 7, 11, 13, 17, 19]")],
 practice=[W3PY,TUTOR]))

A.append(dict(code="MT131", name="الرياضيات المتقطعة", en="Discrete Mathematics", units=4, price=100, summer=150, books=24, stage=2, level="صعبة", icon="point.3.connected.trianglepath.dotted",
 about="المنطق والمجموعات والبراهين والعد والرسوم. هذي رياضيات الكمبيوتر الحقيقية، ومطلوبة قبل M269.",
 prereq=[], prereqNote="اسأل المرشد عن المتطلب السابق",
 videos=[pl("شرح MT131 محدّث","Hipper (د. سهى الشيخ)",12,"PLUQ79Lr0zjCSLf6TDl_G36pk7Vz_5aFNv","E_uQksq5hUU"),
  pl("MT131 كامل مع حل أسئلة","UNI Lectures (د. خالد خشان)",12,"PLAd8vF3r0FU30-6gPnjaJDS1EOUxSMRMR","2ak7sh3y3FE"),
  pl("الرياضيات المتقطعة من الصفر","Dr. Ahmed Hagag",60,"PLxIvc-MGOs6gZlMVYOOEtUHJmfUquCjwz","eFDzhn1Inc4","تأسيس")],
 lessons=[
  L("المنطق","القضية جملة صح أو خطأ. الاقتران ∧ يعني الاثنين صح، والفصل ∨ يعني واحد على الأقل، و¬ يعني النفي.","p → q  خطأ بحالة وحدة:\np صح و q خطأ"),
  L("قانون دي مورغان","نفي (و) يصير (أو) مع نفي الطرفين، والعكس.","¬(p ∧ q) ≡ ¬p ∨ ¬q\n¬(p ∨ q) ≡ ¬p ∧ ¬q"),
  L("المجموعات","الاتحاد ∪ يجمع الكل، والتقاطع ∩ المشترك بس. مجموعة فيها n عنصر لها 2ⁿ مجموعة جزئية.","A={1,2}  B={2,3}\nA ∪ B = {1,2,3}\nA ∩ B = {2}"),
  L("البرهان بالاستقراء","1) اثبتها لأول رقم. 2) افرضها صح عند k. 3) اثبتها عند k+1.","1+2+...+n = n(n+1)/2"),
  L("العد","التباديل يهمها الترتيب، والتوافيق ما يهمها.","P(5,2) = 20\nC(5,2) = 10"),
  L("الرسوم والأشجار","الرسم رؤوس وحواف. والشجرة رسم متصل بدون دورات، وحوافها n-1.","مجموع الدرجات = 2 × عدد الحواف")],
 questions=[
  Q("متى تكون p → q خطأ؟","إذا p صح و q خطأ","إذا p خطأ و q صح","إذا الاثنين خطأ","إذا الاثنين صح",why="الوعد انكسر: الشرط تحقق والنتيجة لا."),
  Q("¬(p ∧ q) تكافئ:","¬p ∨ ¬q","¬p ∧ ¬q","p ∨ q","¬p → q",why="قانون دي مورغان."),
  Q("كم مجموعة جزئية لمجموعة فيها 4 عناصر؟","16","8","4","24",why="2⁴ = 16."),
  Q("A={1,2,3} و B={3,4}. A ∩ B تساوي:","{3}","{1,2,3,4}","{1,2}","{4}",why="العنصر المشترك فقط."),
  Q("عكس العبارة المكافئ (contrapositive) لـ p → q هو:","¬q → ¬p","q → p","¬p → ¬q","p → ¬q",why="هو الوحيد اللي يكافئ الأصل."),
  Q("كم طريقة نختار 2 من 5 بدون ترتيب؟","10","20","25","7",why="C(5,2) = 5×4/2 = 10."),
  Q("كم ناتج 17 mod 5 ؟","2","3","5","12",why="17 = 5×3 + 2."),
  Q("شجرة فيها 8 رؤوس، كم حافة لها؟","7","8","9","16",why="الشجرة حوافها n-1."),
  Q("رسم فيه 6 حواف، مجموع درجات رؤوسه:","12","6","3","36",why="كل حافة تنحسب مرتين."),
  Q("أول خطوة بالاستقراء الرياضي:","إثبات الحالة الأساسية","فرض صحة العبارة عند k","إثباتها عند k+1","إيجاد مثال مضاد",why="لازم تبدأ من أول رقم."),
  Q("الدالة المتباينة (one-to-one) يعني:","ما في مدخلين لهم نفس المخرج","كل عنصر بالمدى له مدخل","كل المدخلات لها نفس المخرج","المجال يساوي المدى",why="كل مخرج يجي من مدخل واحد كحد أقصى.")],
 exercises=[E("جدول الصدق بالبايثون","python","اطبع جدول الصدق لـ p → q.",["لف على True و False لـ p","ولـ q جواها","p → q تساوي (not p) or q"],"تذكر: خطأ بحالة وحدة فقط.","""
for p in (True, False):
    for q in (True, False):
        print(p, q, (not p) or q)""","True True True\nTrue False False\nFalse True True\nFalse False True")],
 practice=[TUTOR, VISU]))

A.append(dict(code="M251", name="البرمجة الشيئية بجافا", en="Object-Oriented Programming", units=8, price=200, summer=300, books=47, stage=3, level="صعبة", icon="cube.transparent",
 about="تبني برامجك من كائنات: كلاسات، وراثة، واجهات واستثناءات. نفس الفكرة اللي تنبني فيها تطبيقات الآيفون.",
 prereq=["TM105"], prereqNote="",
 videos=[pl("شرح M251 بالعربي","بلال شهابات",13,"PLGsUcwQtjt4pb9dktp2HMnbvHfnsXJREv","-ZJKWRfWcu0"),
  pl("شرح M251 كامل","أيمن متولي",26,"PLypVrIK5pYz3UeDKF3iSvKFpmSSQgIZwA","Ku7x5oc9cHM"),
  dict(title="البرمجة الشيئية بجافا من الصفر",channel="عادل نسيم",count=0,tag="تأسيس",url="https://www.youtube.com/playlist?list=PLCInYL3l2AagY7fFlhCrjpLiIFybW3yQv")],
 lessons=[
  L("الكلاس والكائن","الكلاس مخطط، والكائن نسخة حقيقية منه.","class Car {\n  String model;\n  void start() { System.out.println(\"Go\"); }\n}\nCar c = new Car();"),
  L("الباني Constructor","دالة تشتغل أول ما تنشئ الكائن، واسمها نفس اسم الكلاس وبدون نوع إرجاع.","class Car {\n  String model;\n  Car(String m) { this.model = m; }\n}"),
  L("التغليف","خل المتغيرات private، وتحكم فيها بـ getter و setter.","private double balance;\npublic double getBalance() { return balance; }"),
  L("الوراثة","extends تخلي كلاس ياخذ صفات كلاس ثاني، وsuper تنادي باني الأب.","class Dog extends Animal {\n  Dog(String n) { super(n); }\n}"),
  L("تعدد الأشكال","متغير من نوع الأب يشيل كائن من الابن، والدالة اللي تشتغل هي دالة الابن.","Animal a = new Dog(\"Rex\");\na.sound();  // Woof"),
  L("abstract و interface","abstract ما تنشئ منها كائن. والواجهة عقد: أي كلاس يطبقها لازم يكتب دوالها.","interface Shape { double area(); }"),
  L("الاستثناءات","try تجرب، وcatch تمسك الخطأ، وfinally تشتغل بكل الأحوال.","try {\n  int x = 5 / 0;\n} catch (ArithmeticException e) {\n  System.out.println(\"Error\");\n}")],
 questions=[
  Q("شنو العلاقة بين الكلاس والكائن؟","الكلاس مخطط والكائن نسخة منه","الكائن مخطط والكلاس نسخة منه","الاثنين نفس الشي","الكلاس دالة داخل الكائن",why="من كلاس واحد تنشئ كائنات كثيرة."),
  Q("الكلمة اللي تنشئ كائن جديد:","new","create","this","class",why="مثال: new Car()"),
  Q("private تعني إن العضو:","ينشاف داخل نفس الكلاس فقط","ينشاف من كل مكان","ينشاف داخل نفس الباكج","ينشاف بالكلاسات الوارثة",why="وهذا أساس التغليف."),
  Q("الكلمة المستخدمة للوراثة من كلاس:","extends","implements","inherits","super",why="implements للواجهات."),
  Q("super() تنادي:","باني الكلاس الأب","باني نفس الكلاس","دالة main","الكلاس الابن",why="ولازم تكون أول سطر بالباني."),
  Q("Overriding يعني:","الابن يعيد كتابة دالة الأب بنفس التوقيع","دالتين بنفس الاسم ومدخلات مختلفة","حذف دالة الأب نهائياً","استدعاء الدالة أكثر من مرة",why="أما المدخلات المختلفة فهي Overloading."),
  Q("كلاس abstract:","ما تقدر تنشئ منه كائن مباشرة","ما تقدر ترث منه","لازم كل دواله تكون فاضية","ما يقبل متغيرات",why="لازم ترث منه أول."),
  Q("كم كلاس يقدر الكلاس يرث منه مباشرة بجافا؟","واحد","اثنين","بلا حد","ولا واحد",why="بس يقدر يطبق أكثر من واجهة."),
  Q("بلوك finally:","يشتغل صار خطأ أو ما صار","يشتغل إذا صار خطأ فقط","يشتغل إذا ما صار خطأ فقط","يوقف البرنامج",why="نستخدمه لإغلاق الملفات مثلاً."),
  Q("عضو static:","تابع للكلاس نفسه","تابع لكل كائن بروحه","ما تتغير قيمته أبداً","ينشاف من نفس الدالة فقط",why="كل الكائنات تتشارك فيه."),
  Q("ArrayList تختلف عن المصفوفة إنها:","تكبر وتصغر","أسرع بكل العمليات","تقبل الأرقام فقط","ما تسمح بالتكرار",why="المصفوفة حجمها ثابت.")],
 exercises=[
  E("كلاس طالب","java","اكتب كلاس Student فيه اسم ودرجة، ودالة passed ترجع true إذا الدرجة 60 أو أكثر.",["عرّف المتغيرات private","اكتب الباني","اكتب passed","أنشئ طالب وجربه"],"passed ترجع مقارنة مباشرة: return grade >= 60;","""
class Student {
  private String name;
  private int grade;
  Student(String name, int grade) {
    this.name = name;
    this.grade = grade;
  }
  boolean passed() { return grade >= 60; }
  String getName() { return name; }
}
public class Main {
  public static void main(String[] args) {
    Student s = new Student("Ali", 72);
    System.out.println(s.getName() + " " + s.passed());
  }
}""","Ali true"),
  E("أشكال وواجهة","java","واجهة Shape فيها area. طبّقها بـ Square و Rect، واطبع مساحة مربع 4 ومستطيل 3×5.",["اكتب الواجهة","اكتب الكلاسين مع implements","حطهم بمصفوفة Shape ولف عليهم"],"المصفوفة من نوع Shape تشيل الاثنين، وهذا هو تعدد الأشكال.","""
interface Shape { int area(); }
class Square implements Shape {
  int s;
  Square(int s) { this.s = s; }
  public int area() { return s * s; }
}
class Rect implements Shape {
  int w, h;
  Rect(int w, int h) { this.w = w; this.h = h; }
  public int area() { return w * h; }
}
public class Main {
  public static void main(String[] args) {
    Shape[] all = { new Square(4), new Rect(3, 5) };
    for (Shape x : all) System.out.println(x.area());
  }
}""","16\n15"),
  E("حساب بنكي آمن","java","كلاس Account يرفض السحب إذا الرصيد ما يكفي ويرمي استثناء. جرب تسحب 80 من 50.",["خل الرصيد private","بدالة withdraw افحص المبلغ","ارمي IllegalArgumentException","امسكه بـ catch واطبع رسالته"],"throw new IllegalArgumentException(\"...\")","""
class Account {
  private int balance;
  Account(int b) { balance = b; }
  void withdraw(int x) {
    if (x > balance) throw new IllegalArgumentException("Not enough");
    balance -= x;
  }
}
public class Main {
  public static void main(String[] args) {
    Account a = new Account(50);
    try {
      a.withdraw(80);
    } catch (IllegalArgumentException e) {
      System.out.println(e.getMessage());
    }
  }
}""","Not enough")],
 practice=[W3JV,CBAT,GDBJ]))

A.append(dict(code="TM112", name="مقدمة في الحوسبة وتقنية المعلومات (II)", en="Computing and IT 2", units=8, price=200, summer=300, books=13, stage=3, level="متوسطة", icon="desktopcomputer",
 about="تكملة البايثون مع معمارية الكمبيوتر والسحابة والشبكات اللاسلكية وأمن المعلومات.",
 prereq=["M110"], prereqNote="",
 videos=[pl("TM112 المنهج الجديد","محمد تمّام",17,"PLWzHi5gXsmk4","rqo8kUmEFeI"),
  pl("شرح TM112","أيمن متولي",15,"PLypVrIK5pYz3e5rK3vpREBZWkIGcvFQaL","R_2EIzt1ZnE"),
  pl("TM112 أسبوع بأسبوع","AOU courses",12,"PLcR0DY7tndFplEHwuIbsvctoy6HdH6_bh","DDD-qB4x00U")],
 lessons=[
  L("داخل الكمبيوتر","المعالج CPU ينفذ الأوامر، وRAM ذاكرة مؤقتة تنمسح إذا طفى الجهاز، والتخزين دائم.","Fetch → Decode → Execute"),
  L("الحوسبة السحابية","تستأجر موارد عبر الإنترنت: IaaS أجهزة، PaaS بيئة تطوير، SaaS برنامج جاهز.","SaaS: Gmail\nIaaS: Virtual Machine"),
  L("اللاسلكي وتحديد الموقع","GPS يحسب موقعك من توقيت إشارات 4 أقمار أو أكثر. وWi-Fi للمسافات القريبة.",""),
  L("أمن المعلومات","مثلث CIA: السرية، السلامة، والتوفر. التشفير يحمي السرية والـ hash يكشف التعديل.","Confidentiality\nIntegrity\nAvailability"),
  L("تقسيم المشكلة","قسّم البرنامج لدوال صغيرة، وكل دالة تسوي شي واحد بس.","def read_data(): ...\ndef process(data): ...\ndef show(result): ...")],
 questions=[
  Q("أي ذاكرة تنمسح إذا طفى الجهاز؟","RAM","SSD","ROM","القرص الصلب",why="RAM ذاكرة متطايرة."),
  Q("الترتيب الصحيح لدورة المعالج:","Fetch ثم Decode ثم Execute","Decode ثم Fetch ثم Execute","Execute ثم Fetch ثم Decode","Fetch ثم Execute ثم Decode",why="يجلب الأمر، يفهمه، ينفذه."),
  Q("Gmail مثال على:","SaaS","IaaS","PaaS","LAN",why="برنامج جاهز تستخدمه من المتصفح."),
  Q("كم قمر على الأقل يحتاج GPS لموقع ثلاثي الأبعاد؟","4","1","2","10",why="ثلاثة للموقع والرابع لتصحيح الوقت."),
  Q("ضمان إن البيانات ما تعدلت هو:","السلامة Integrity","السرية Confidentiality","التوفر Availability","التخزين Storage",why="السلامة تعني إنها وصلت بدون تغيير."),
  Q("هجوم يغرق الموقع بالطلبات لين يطيح يضرب:","التوفر","السرية","السلامة","الملكية الفكرية",why="هذا DoS، والمستخدمين ما يقدرون يدخلون."),
  Q("رسالة مزورة تطلب كلمة السر اسمها:","Phishing","Firewall","Backup","Compiler",why="التصيد يعتمد على خداع الشخص."),
  Q("فايدة تقسيم البرنامج لدوال:","أسهل بالقراءة والاختبار","يصير الكود أطول دايم","يلغي الحاجة للمتغيرات","يمنع كل الأخطاء",why="كل دالة تختبرها بروحها."),
  Q("كم byte بالـ kilobyte بالنظام العشري؟","1000","1024","100","8",why="KB = 1000، أما KiB = 1024."),
  Q("المصادقة الثنائية تعني:","كلمة سر مع إثبات ثاني","كلمتين سر متشابهتين","حسابين لنفس الشخص","تغيير كلمة السر مرتين",why="شي تعرفه وشي تملكه.")],
 exercises=[E("فاحص كلمة السر","python","اكتب دالة strong ترجع True إذا الكلمة 8 أحرف أو أكثر وفيها رقم وحرف كبير. جربها على Kuwait2026 وعلى hello.",["افحص الطول","افحص وجود رقم بـ any","افحص حرف كبير","اربطهم بـ and"],"any(c.isdigit() for c in p)","""
def strong(p):
    return (len(p) >= 8
            and any(c.isdigit() for c in p)
            and any(c.isupper() for c in p))

print(strong("Kuwait2026"), strong("hello"))""","True False"),
  E("تشفير قيصر","python","حرّك كل حرف 3 خانات بكلمة hello.",["ord يحول الحرف لرقم","زيد 3 وخذ الباقي على 26","chr يرجعه حرف"],"(ord(c) - 97 + 3) % 26 + 97","""
def caesar(text, k):
    return "".join(chr((ord(c) - 97 + k) % 26 + 97) for c in text)

print(caesar("hello", 3))""","khoor")],
 practice=[W3PY,TUTOR]))
