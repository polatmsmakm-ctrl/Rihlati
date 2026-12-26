# -*- coding: utf-8 -*-
"""محاضرات جامعات بالإنجليزي. كل رابط انفتح وتأكدنا من عنوانه وصاحبه (ديسمبر 2026)."""
S, D = "ابدأ فيه", "تعمّق"
def u(title, uni, count, lst, first=None, tag=S):
    url = f"https://www.youtube.com/watch?v={first}&list={lst}" if first else f"https://www.youtube.com/playlist?list={lst}"
    return dict(title=title, channel=uni, count=count, tag=tag, url=url)
OCW="PLUl4u3cNGP6"
CS106A=lambda t=S: u("CS106A Programming Methodology (Java)","Stanford",28,"PL84A56BC7F4A1F852","KkMDCCdjyW8",t)
JAVA=u("Programming in Java","IIT Kharagpur",61,"PLbRMhDVUMngcx5xHChJ-f7ofxZI4JzuQR","J_d1fJy90GY")
CS61B=lambda t: u("CS61B Data Structures (Java)","UC Berkeley",39,"PLu0nzW8Es1x3TmpwQRLMQwCtulEd43ZY8","OT1kliTw0ko",t)
CS50P=u("CS50P Programming with Python","Harvard",11,"PLhQjrBD2T3817j24-GogXmWqO5Q5vYy0V")
PY6=lambda t: u("6.0001 Computer Science in Python","MIT",38,OCW+"3WbdFxL8giv4yhgdMGaZNA",tag=t)
TECH=u("CS50 Understanding Technology","Harvard",6,"PLhQjrBD2T382p8amnvUp1rws1p7n7gJ2p","6mbFO0ZLMW8")
CYBER=u("CS50 Introduction to Cybersecurity","Harvard",6,"PLhQjrBD2T383Cqo5I1oRrbC1EKRAKGKUE","kmJlnUfMd7I")
SEC=u("6.858 Computer Systems Security","MIT",22,OCW+"2K2DjQLRxDNRi0z2IRWnNh","GqmQg-cszw4",D)
COMM=lambda t: u("6.02 Digital Communication Systems","MIT",24,OCW+"3ZWyJMdWIVtyweopUN3xt3","BtaVq2g17G0",t)
MISSING=u("The Missing Semester (Git, Shell, Tools)","MIT",11,"PLyzOVJj3bHQuloKGG59rS43e29ro7I57J")
SPEAK=dict(title="How to Speak",channel="MIT",count=1,tag="للمناقشة",url="https://www.youtube.com/watch?v=Unzc731iCUY")
VIDEOS = {
 "MT101":[u("College Algebra","University of Missouri–Kansas City",40,"PLD52B4F96C55F2750","1Amt_-uB9QQ")],
 "TM105":[JAVA, CS106A(D)],
 "M110":[CS50P, PY6(D)],
 "MT131":[u("6.1200J Mathematics for Computer Science","MIT",24,OCW+"1VNvICqk2HXJTonnKgAc9d")],
 "M251":[CS61B(S), u("CS61B Inheritance (Java)","UC Berkeley",8,"PL8FaHk7qbOD64f0vO7ouRCX1cPEcR0XqW","mBeUFtA6dZ0",D)],
 "TM112":[TECH, PY6(S), CYBER],
 "M269":[u("6.006 Introduction to Algorithms","MIT",32,OCW+"3EdVPNLG3ToM6LaEUuStEY")],
 "MST129":[u("18.01 Single Variable Calculus","MIT",35,"PL590CCC2BC5AF3BC1","7K1sB05pE0A"), u("18.02 Multivariable Calculus","MIT",35,"PL4C4C8A7D06566F38","PxCxlsl_YwY",D)],
 "MT132":[u("18.06 Linear Algebra (Gilbert Strang)","MIT",36,"PLE7DDD91010BC51F8"), u("ENGR108 Applied Linear Algebra","Stanford",54,"PLoROMvodv4rMz-WbFQtNUsUElIh2cPmN9","oR6G1MUMveE",D)],
 "TM255":[TECH, u("Human Computer Interaction","IIIT Delhi (NPTEL)",45,"PLyqSpQzTE6M-KVz-9blW7qq_LgDPSOtEE","-BCmlDXGQws"), u("Human-Computer Interaction Seminar","Stanford",25,"PLcPsX6cOVgCLWAh0dL2eFSwNo5plb78Rf","5aKZwKFFDYw",D), CYBER],
 "TM103":[u("Digital Circuits and Computer Architecture","ETH Zurich",23,"PL5Q2soXY2Zi-IXWTT7xoNYpst5-zdZQ6y"), u("Computer Architecture","Carnegie Mellon",39,"PL5PHm2jkkXmi5CxxI7b3JCL1TWybTDtKq",tag=D)],
 "TM260":[CYBER, SEC],
 "T215B":[COMM(S), u("CS161 Computer Security","UC Berkeley",15,"PLfBkt1-_BHX8kQZhisgrCLAnuAd3-Ek5U",tag=D)],
 "TM351":[u("CS50 Databases with SQL","Harvard",8,"PLhQjrBD2T382v1MBjNOhPu9SiJ1fsD4C0"), u("15-445 Database Systems","Carnegie Mellon",25,"PLSE8ODhjZXjYMAgsGH-GtY5rJYZ6zjsd5","7NPIENPr-zk",D)],
 "TM354":[u("CS169 Software Engineering","UC Berkeley",26,"PLkFD6_40KJIxCKgzL0uysjsAtfY3JawLS"), u("COMP1531 Software Engineering","UNSW Sydney",17,"PLxmsQaZsRXBRsn6Vk1RFo6hOlioMMdQBL",tag=D)],
 "TM471-I":[MISSING, SPEAK],
 "MT390":[u("Intro to Digital Image Processing","Rensselaer (RPI)",29,"PLuh62Q4Sv7BUf60vkjePfcOQc8sHxmnDX")],
 "TM355":[COMM(S), u("6.450 Principles of Digital Communications","MIT",24,"PL2AD004D035C24F21","KXFF8m4uGDc",D)],
 "TM471-II":[SPEAK, MISSING],
}
