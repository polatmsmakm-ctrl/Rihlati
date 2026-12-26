# -*- coding: utf-8 -*-
"""يبني course.json ويفحص المحتوى ويشغّل كل حلول بايثون وجافا وSQL فعلياً."""
import re, json, subprocess, sys, tempfile, pathlib, sqlite3, collections
sys.path.insert(0, str(pathlib.Path(__file__).parent))
from content_a import A
from content_b import B
C = A + B
from videos import VIDEOS
assert set(VIDEOS)=={c["code"] for c in C}
for c in C: c["videos"]=[dict(v) for v in VIDEOS[c["code"]]]
# قوائم المحاضرات من فحص "Check videos". القائمة الفاضية معناها الجامعة تمنع التشغيل خارج يوتيوب.
LISTS=json.load(open(pathlib.Path(__file__).parent/"playlists.json"))
def clean(t):
    t=re.sub(r"^\[CS161 FA25\] |^COMP1531 |^CS61B 2023, Lec 12 |^CS169 Fa19 (?=\d)|^College Algebra - (?=Lecture)|^Digital Circuits - (?=Lecture)|^Introduction to Algorithms - ","",t)
    t=re.sub(r"\s*\| MIT .*$| - CS50's Understanding Technology 2017$| \(CMU Intro to Database Systems\)$| \((ETH Zurich, )?Spring 2017\)$| \(2020\)$","",t)
    t=re.sub(r"\s*- (Carnegie Mellon|CMU) - (Comp\. Arch\.|Computer Architecture).*$","",t)
    return re.sub(r"\s+"," ",t).strip()
for c in C:
    for v in c["videos"]:
        items=LISTS[re.search(r"list=([\w-]+)|v=([\w-]+)$",v["url"]).group(0).split("=")[1]]
        v["items"]=[dict(id=i,title=clean(t)) for i,t in items]
        if items: v["count"]=len(items)
order=[1,2,3,4,5,6,7,8]
C.sort(key=lambda c: order.index(c["stage"]))
errs=[]
assert len(C)==19, len(C)
codes={c["code"] for c in C}
sheet={"M110":(8,200,300,18),"M251":(8,200,300,47),"M269":(8,200,300,19),"MST129":(4,100,150,23),"MT101":(3,75,113,13),"MT131":(4,100,150,24),"MT132":(4,100,150,24),"MT390":(3,75,113,18),"T215B":(8,200,300,0),"TM103":(4,100,150,24),"TM105":(4,100,150,47),"TM112":(8,200,300,13),"TM255":(8,200,300,13),"TM260":(4,100,150,14),"TM351":(8,200,300,13),"TM354":(8,200,300,13),"TM355":(8,200,300,13),"TM471-I":(4,100,150,13),"TM471-II":(4,100,150,13)}
assert codes==set(sheet)
stage={c["code"]:c["stage"] for c in C}
ran=0
for c in C:
    if sheet[c["code"]]!=(c["units"],c["price"],c["summer"],c["books"]): errs.append(("sheet",c["code"]))
    for p in c["prereq"]:
        if stage[p]>=stage[c["code"]]: errs.append(("prereq",c["code"],p))
    for i,q in enumerate(c["questions"]):
        q["id"]=f'{c["code"]}-q{i+1}'
        if len(q["options"])!=4 or len(set(q["options"]))!=4: errs.append(("opts",q["id"]))
    for i,l in enumerate(c["lessons"]): l["id"]=f'{c["code"]}-l{i+1}'
    for i,v in enumerate(c["videos"]): v["id"]=f'{c["code"]}-v{i+1}'
    for i,e in enumerate(c["exercises"]):
        e["id"]=f'{c["code"]}-e{i+1}'
        with tempfile.TemporaryDirectory() as d:
            if e["lang"]=="python":
                r=subprocess.run([sys.executable,"-c",e["solution"]],capture_output=True,text=True)
            elif e["lang"]=="java":
                pathlib.Path(d,"Main.java").write_text(e["solution"])
                r=subprocess.run(["javac","Main.java"],cwd=d,capture_output=True,text=True)
                if r.returncode==0: r=subprocess.run(["java","Main"],cwd=d,capture_output=True,text=True)
            else:
                db=sqlite3.connect(":memory:"); db.execute("create table students(name,grade,course)")
                db.executemany("insert into students values(?,?,?)",[("Ali",80,"A"),("Sara",50,"B"),("Omar",95,"A")])
                db.execute(e["solution"]).fetchall(); ran+=1; continue
            ran+=1
            if r.returncode or r.stdout.strip()!=e["output"]: errs.append(("run",e["id"],r.stdout,r.stderr[-300:],e["output"]))
print("units",sum(c["units"] for c in C),"price",sum(c["price"] for c in C),"books",sum(c["books"] for c in C))
print("stages",{s:sum(c["units"] for c in C if c["stage"]==s) for s in range(1,9)})
print("questions",sum(len(c["questions"]) for c in C),"lessons",sum(len(c["lessons"]) for c in C),"videos",sum(len(c["videos"]) for c in C),"exercises",ran)
longest=sum(1 for c in C for q in c["questions"] if len(q["options"][0])>max(map(len,q["options"][1:])))
print("correct-is-longest",longest)
print("ERRORS",errs)
if errs: sys.exit(1)
AR=r"\u0600-\u06FF"
def iso(t):
    """يعزل المقاطع الإنجليزية والرياضية عشان ما تنقلب داخل النص العربي."""
    if not re.search(f"[{AR}]",t):
        return "\u2066"+t+"\u2069" if re.search(r"[A-Za-z0-9]",t) else t
    def f(m):
        r=m.group(0); lead=re.match(r"[\s:.,!\"]*",r).group(0); core=r[len(lead):]
        tail=re.search(r"[\s:.,!\"]*$",core).group(0); core=core[:len(core)-len(tail)]
        while core.startswith("(") and core.count("(")>core.count(")"): lead+="("; core=core[1:]
        while core.endswith(")") and core.count(")")>core.count("("): tail=")"+tail; core=core[:-1]
        while core and core[-1] in " (": tail=core[-1]+tail; core=core[:-1]
        while core and core[0] in " )،": lead+=core[0]; core=core[1:]
        if core.count("(")==core.count(")")+1:
            i=core.rfind("("); L="\u2066"; R="\u2069"
            return lead+L+core[:i].rstrip()+R+" ("+L+core[i+1:]+R+tail
        return lead+("\u2066"+core+"\u2069" if re.search(r"[A-Za-z0-9]",core) else core)+tail
    return re.sub(f"[^{AR}\n]+",f,t)
for c in C:
    for k in ("name","about","prereqNote"): c[k]=iso(c[k])
    for l in c["lessons"]: l["title"]=iso(l["title"]); l["body"]=iso(l["body"])
    for v in c["videos"]: v["title"]=iso(v["title"]); v["channel"]=iso(v["channel"])
    for v in c["videos"]:
        for x in v["items"]: x["title"]=iso(x["title"])
    for e in c["exercises"]:
        for k in ("title","task","hint"): e[k]=iso(e[k])
        e["steps"]=[iso(x) for x in e["steps"]]
    for x in c["practice"]: x["name"]=iso(x["name"]); x["note"]=iso(x["note"])
    for q in c["questions"]:
        q["q"]=iso(q["q"]); q["why"]=iso(q["why"]); q["options"]=[iso(o) for o in q["options"]]
json.dump(C,open(pathlib.Path(__file__).parent.parent/"Rihlati/courses.json","w"),ensure_ascii=False,indent=1)
