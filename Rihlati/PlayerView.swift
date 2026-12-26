import SwiftUI
import WebKit
import AVFoundation
import SafariServices

/// شنو نشغل: كورس من التطبيق أو رابط أضافه الطالب.
struct PlayTarget: Identifiable {
    let id: String          // رقم القائمة أو الفيديو، ونحفظ فيه مكان التوقف
    let title, source: String
    let items: [Lecture]    // فاضية إذا الرابط قائمة أضافها الطالب، ونجيبها من المشغل
    let list: String?
    let page: String        // صفحة يوتيوب نفسها

    init?(_ v: Video) {
        guard !v.items.isEmpty else { return nil }
        id = YouTubeLink.parse(v.url).flatMap { $0.list ?? $0.video } ?? v.id
        title = v.title; source = v.channel; items = v.items; list = nil; page = v.url
    }

    init?(_ l: MyLink) {
        guard let p = YouTubeLink.parse(l.url), let key = p.list ?? p.video else { return nil }
        id = key; title = l.title; source = "من إضافتك"; list = p.list; page = l.url
        items = p.list == nil ? [Lecture(id: key, title: l.title)] : []
    }
}

enum YouTubeLink {
    static func parse(_ s: String) -> (video: String?, list: String?)? {
        guard let c = URLComponents(string: s), let host = c.host?.lowercased() else { return nil }
        func ok(_ x: String?) -> String? {
            guard let x, x.count >= 6, x.count <= 64,
                  x.unicodeScalars.allSatisfy({ $0.isASCII && (CharacterSet.alphanumerics.contains($0) || $0 == "-" || $0 == "_") }) else { return nil }
            return x
        }
        let q = Dictionary((c.queryItems ?? []).map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { a, _ in a })
        let path = c.path.split(separator: "/").map(String.init)
        var video = ok(q["v"])
        if host == "youtu.be" { video = ok(path.first) }
        if path.count > 1, ["shorts", "live", "embed"].contains(path[0]) { video = ok(path[1]) }
        // قوائم المكس (RD) يوتيوب يصنعها بروحه وما تشتغل بالمشغل.
        let list = ok(q["list"]).flatMap { $0.hasPrefix("RD") ? nil : $0 }
        return video == nil && list == nil ? nil : (video, list)
    }
}

/// مكان التوقف لكل كورس.
enum VideoMemory {
    struct Spot: Codable { var video: String; var time: Double }
    private static let key = "rihlati.video.v1"
    private static var all: [String: Spot] {
        get { UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode([String: Spot].self, from: $0) } ?? [:] }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: key) }
    }
    static func spot(_ id: String) -> Spot? { all[id] }
    static func save(_ id: String, _ s: Spot) { all[id] = s }
}

@MainActor
final class PlayerModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
    @Published var items: [Lecture]
    @Published var index = 0
    @Published var loading = true
    @Published var problem: String?
    @Published var rate = 1.0 { didSet { js("setRate(\(rate))") } }
    var onWatched: ((String) -> Void)?
    var onPlaying: (() -> Void)?

    let target: PlayTarget
    let web: WKWebView
    private var ready = false
    private var time = 0.0
    private static let host = (Bundle.main.bundleIdentifier ?? "com.rashid.rihlati").lowercased()

    /// بدون هالوسيط الصفحة تظل بالذاكرة والصوت يكمل بعد ما تطلع.
    private final class Relay: NSObject, WKScriptMessageHandler {
        weak var model: PlayerModel?
        func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
            guard let b = m.body as? [String: Any] else { return }
            model?.handle(b)
        }
    }

    init(_ t: PlayTarget) {
        target = t
        items = t.items
        let relay = Relay()
        let conf = WKWebViewConfiguration()
        conf.allowsInlineMediaPlayback = true
        conf.mediaTypesRequiringUserActionForPlayback = []
        conf.preferences.isElementFullscreenEnabled = true
        conf.userContentController.add(relay, name: "yt")
        web = WKWebView(frame: .zero, configuration: conf)
        super.init()
        relay.model = self
        web.navigationDelegate = self
        web.uiDelegate = self
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.accessibilityLabel = "مشغل الفيديو"
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        if let s = VideoMemory.spot(t.id), let i = items.firstIndex(where: { $0.id == s.video }) { index = i }
        start()
    }

    var current: Lecture? { items.indices.contains(index) ? items[index] : nil }
    var pageURL: String { current.map { "https://www.youtube.com/watch?v=\($0.id)" } ?? target.page }

    func start() {
        loading = true; problem = nil; ready = false
        // يوتيوب يطلب إن التطبيق يعرّف نفسه بعنوان، وبدونه يطلع خطأ 153.
        web.loadHTMLString(Self.html(origin: "https://" + Self.host, list: items.isEmpty ? target.list : nil),
                           baseURL: URL(string: "https://" + Self.host))
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 20_000_000_000)
            guard let self, !self.ready, self.problem == nil else { return }
            self.loading = false
            self.problem = "المشغل ما فتح. تأكد من الإنترنت وجرب مرة ثانية."
        }
    }

    func play(_ i: Int, from t: Double = 0) {
        guard items.indices.contains(i) else { return }
        index = i; time = t; problem = nil; loading = true
        VideoMemory.save(target.id, .init(video: items[i].id, time: t))
        js("load('\(items[i].id)',\(Int(t)))")
    }

    func pause() { js("pause()") }
    private func js(_ s: String) { if ready { web.evaluateJavaScript(s, completionHandler: nil) } }

    private func begin() {
        guard !items.isEmpty else { return }
        let s = VideoMemory.spot(target.id)
        play(index, from: s?.video == current?.id ? (s?.time ?? 0) : 0)
    }

    fileprivate func handle(_ b: [String: Any]) {
        #if DEBUG
        DebugLog.add("\(b)")
        #endif
        switch b["e"] as? String {
        case "ready":
            ready = true
            if !items.isEmpty { begin() }
        case "list":
            let ids = b["ids"] as? [String] ?? []
            guard !ids.isEmpty else { loading = false; problem = "ما قدرنا نفتح هالقائمة داخل التطبيق."; return }
            items = ids.enumerated().map { Lecture(id: $1, title: "فيديو \($0 + 1)") }
            if let s = VideoMemory.spot(target.id), let i = items.firstIndex(where: { $0.id == s.video }) { index = i }
            begin()
            loadTitles()
        case "time":
            guard let c = current, b["id"] as? String == c.id, let t = b["t"] as? Double else { return }
            let d = b["d"] as? Double ?? 0
            time = t
            // إذا وصل آخر الفيديو نبدأه من الأول المرة الياية.
            VideoMemory.save(target.id, .init(video: c.id, time: t < 10 || (d > 0 && t > d - 20) ? 0 : t))
        case "state":
            guard let s = b["s"] as? Int else { return }
            if s == 1 { loading = false; problem = nil; onPlaying?() }
            if s == 2 || s == 5 { loading = false }
            if s == 0, let c = current, b["id"] as? String == c.id {
                onWatched?(c.id)
                if index + 1 < items.count { play(index + 1) }
            }
        case "blocked": loading = false
        case "error":
            loading = false
            switch b["c"] as? Int {
            case 100: problem = "هالفيديو انحذف أو صار خاص."
            case 101, 150: problem = "يوتيوب ما سمح بتشغيله هني. افتحه من صفحة يوتيوب، وإذا مشغل VPN طفه وجرب."
            default: problem = "الفيديو ما اشتغل. جرب مرة ثانية أو افتحه من صفحة يوتيوب."
            }
        default: break
        }
    }

    private func loadTitles() {
        let ids = items.map(\.id)
        Task { [weak self] in
            for (i, id) in ids.prefix(100).enumerated() {
                guard let u = URL(string: "https://www.youtube.com/oembed?format=json&url=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3D\(id)"),
                      let (d, _) = try? await URLSession.shared.data(from: u),
                      let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any], let t = o["title"] as? String else { continue }
                guard let self else { return }
                if self.items.indices.contains(i), self.items[i].id == id { self.items[i] = Lecture(id: id, title: t) }
            }
        }
    }

    // أي رابط داخل المشغل (مثل شعار يوتيوب) يفتح برا وما يخرب الصفحة.
    func webView(_ w: WKWebView, decidePolicyFor a: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard a.targetFrame?.isMainFrame == true, let u = a.request.url, u.scheme != "about", u.host?.lowercased() != Self.host else { return decisionHandler(.allow) }
        decisionHandler(.cancel)
        if a.navigationType == .linkActivated { openLink(u.absoluteString) }
    }

    func webView(_ w: WKWebView, createWebViewWith c: WKWebViewConfiguration, for a: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let u = a.request.url, u.scheme == "https" { openLink(u.absoluteString) }
        return nil
    }

    func webViewWebContentProcessDidTerminate(_ w: WKWebView) { start() }

    private static func html(origin: String, list: String?) -> String {
        #if DEBUG
        // مشغل وهمي للفحص، لأن يوتيوب يحجب سيرفرات البناء.
        let api = UserDefaults.standard.bool(forKey: "fakeYT") ? """
        <script>window.YT={Player:function(i,o){var s=this,id='',t=0,st=-1,r=1;function e(x){st=x;o.events.onStateChange({data:x})}
        s.getVideoData=function(){return{video_id:id}};s.getCurrentTime=function(){return t};s.getDuration=function(){return 100};s.getPlayerState=function(){return st};
        s.getPlaybackRate=function(){return r};s.setPlaybackRate=function(x){r=x};s.pauseVideo=function(){e(2)};
        s.loadVideoById=function(v){id=v.videoId;t=v.startSeconds;r=1;e(-1);e(3);setTimeout(function(){e(1);t+=50},300);setTimeout(function(){tick();if(window.n=(window.n||0)+1,n<3){t=100;e(0)}},5000)};
        setTimeout(function(){o.events.onReady()},200)}};onYouTubeIframeAPIReady()</script>
        """ : "<script src=\"https://www.youtube.com/iframe_api\"></script>"
        #else
        let api = "<script src=\"https://www.youtube.com/iframe_api\"></script>"
        #endif
        return """
        <!doctype html><html><head>
        <meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1">
        <meta name="referrer" content="strict-origin-when-cross-origin">
        <style>html,body{margin:0;height:100%;background:#000;overflow:hidden}iframe,#p{position:absolute;inset:0;width:100%;height:100%;border:0}</style>
        </head><body><div id="p"></div><script>
        var p,rate=1,list=\(list.map { "'\($0)'" } ?? "null");
        function post(o){window.webkit.messageHandlers.yt.postMessage(o)}
        function vid(){try{return (p.getVideoData()||{}).video_id||''}catch(e){return ''}}
        function load(id,t){p.loadVideoById({videoId:id,startSeconds:t})}
        function pause(){p.pauseVideo()}
        function setRate(r){rate=r;p.setPlaybackRate(r)}
        function tick(){if(p&&p.getCurrentTime)post({e:'time',id:vid(),t:p.getCurrentTime()||0,d:p.getDuration()||0})}
        function find(){p.cuePlaylist({listType:'playlist',list:list});var n=0,h=setInterval(function(){
          var l=p.getPlaylist&&p.getPlaylist();if((l&&l.length)||++n>50){clearInterval(h);post({e:'list',ids:l||[]})}},250)}
        function onYouTubeIframeAPIReady(){p=new YT.Player('p',{width:'100%',height:'100%',
          playerVars:{playsinline:1,rel:0,fs:1,cc_load_policy:1,cc_lang_pref:'en',hl:'en',origin:'\(origin)',widget_referrer:'\(origin)'},
          events:{onReady:function(){post({e:'ready'});if(list)find()},
          onStateChange:function(e){if(e.data==1&&p.getPlaybackRate()!=rate)p.setPlaybackRate(rate);tick();post({e:'state',s:e.data,id:vid()})},
          onAutoplayBlocked:function(){post({e:'blocked'})},
          onError:function(e){post({e:'error',c:e.data})}}});
          setInterval(function(){if(p.getPlayerState&&p.getPlayerState()==1)tick()},4000)}
        </script>\(api)</body></html>
        """
    }
}

struct PlayerWeb: UIViewRepresentable {
    let model: PlayerModel
    func makeUIView(context: Context) -> WKWebView { model.web }
    func updateUIView(_ v: WKWebView, context: Context) {}
}

struct PlayerView: View {
    @EnvironmentObject var store: Store
    @StateObject private var m: PlayerModel
    @State private var page: PageLink?

    init(_ t: PlayTarget) { _m = StateObject(wrappedValue: PlayerModel(t)) }

    var body: some View {
        GeometryReader { g in
            let phone = UIDevice.current.userInterfaceIdiom == .phone
            let land = phone && g.size.width > g.size.height
            let full = CGSize(width: g.size.width + g.safeAreaInsets.leading + g.safeAreaInsets.trailing,
                              height: g.size.height + g.safeAreaInsets.top + g.safeAreaInsets.bottom)
            let h = land ? min(full.height, full.width * 9 / 16) : min(g.size.width * 9 / 16, g.size.height * 0.55)
            VStack(spacing: 0) {
                PlayerWeb(model: m)
                    .overlay { cover }
                    .frame(width: h * 16 / 9, height: h)
                    .frame(maxWidth: .infinity, maxHeight: land ? .infinity : h)
                    .background(Color.black)
                    .overlay(alignment: .topLeading) {
                        if land {
                            Button { Orientation.rotate(.portrait) } label: {
                                Image(systemName: "arrow.down.right.and.arrow.up.left").frame(width: 44, height: 44)
                                    .background(.black.opacity(0.5), in: Circle())
                            }.foregroundColor(.white).padding(16).accessibilityLabel("تصغير الشاشة")
                        }
                    }
                if !land { details(phone: phone) }
            }
            .frame(width: land ? full.width : g.size.width, height: land ? full.height : g.size.height)
            .ignoresSafeArea(edges: land ? .all : [])
            .toolbar(land ? .hidden : .visible, for: .navigationBar)
            .statusBarHidden(land)
            .persistentSystemOverlays(land ? .hidden : .automatic)
        }
        .background(TechBackground())
        .toolbar(.hidden, for: .tabBar)
        .navigationTitle(m.target.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Theme.deep, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .foregroundColor(.white)
        .fullScreenCover(item: $page) { SafariPage(url: $0.url).ignoresSafeArea() }
        .onAppear {
            Orientation.allowLandscape(true)
            m.onWatched = { store.setWatched($0, true) }
            m.onPlaying = { store.markToday() }
        }
        .onDisappear { Orientation.allowLandscape(false) }
    }

    @ViewBuilder private var cover: some View {
        if let p = m.problem {
            VStack(spacing: 12) {
                Text(p).font(.subheadline).multilineTextAlignment(.center)
                HStack {
                    Button("جرب مرة ثانية") { m.start() }.buttonStyle(GhostButton())
                    Button("صفحة يوتيوب") { openPage() }.buttonStyle(GhostButton())
                }
            }.padding(16).frame(maxWidth: .infinity, maxHeight: .infinity).background(Theme.deep)
        } else if m.loading {
            ProgressView().tint(.white).controlSize(.large).allowsHitTesting(false)
        }
    }

    private func openPage() {
        m.pause()
        if let u = URL(string: m.pageURL) { page = PageLink(url: u) }
    }

    private func details(phone: Bool) -> some View {
        ScrollViewReader { r in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if let c = m.current { controls(c, phone: phone) }
                    ForEach(Array(m.items.enumerated()), id: \.element.id) { i, l in
                        row(i, l).id(l.id)
                    }
                }
                .padding(16).frame(maxWidth: 760).frame(maxWidth: .infinity)
            }
            .onAppear { if m.index > 2, let c = m.current { r.scrollTo(c.id, anchor: .center) } }
        }
    }

    private func controls(_ c: Lecture, phone: Bool) -> some View {
        let seen = store.isWatched(c.id)
        return Card {
            Text(c.title).font(.headline).fixedSize(horizontal: false, vertical: true)
            Text("\(m.target.source)، محاضرة \(m.index + 1) من \(m.items.count)").font(.subheadline).foregroundColor(Theme.soft)
            HStack(spacing: 8) {
                Button("السابقة") { m.play(m.index - 1) }.buttonStyle(GhostButton())
                    .disabled(m.index == 0).opacity(m.index == 0 ? 0.4 : 1)
                Button("التالية") { m.play(m.index + 1) }.buttonStyle(GhostButton())
                    .disabled(m.index + 1 >= m.items.count).opacity(m.index + 1 >= m.items.count ? 0.4 : 1)
            }
            Button { store.setWatched(c.id, !seen) } label: {
                Label(seen ? "شفتها" : "علّمها كمشاهدة", systemImage: seen ? "checkmark.circle.fill" : "circle")
            }.buttonStyle(GhostButton())
            HStack {
                Menu {
                    Picker("السرعة", selection: $m.rate) {
                        ForEach([0.75, 1, 1.25, 1.5, 1.75, 2], id: \.self) { Text(verbatim: "\($0.formatted(.number.locale(Locale(identifier: "en_US"))))x").tag($0) }
                    }
                } label: { Label("السرعة \u{2066}\(m.rate.formatted(.number.locale(Locale(identifier: "en_US"))))x\u{2069}", systemImage: "speedometer").frame(minHeight: 44) }
                Spacer()
                if phone {
                    Button { Orientation.rotate(.landscapeRight) } label: {
                        Label("شاشة كاملة", systemImage: "arrow.up.left.and.arrow.down.right").frame(minHeight: 44)
                    }
                }
            }.font(.subheadline.weight(.semibold)).foregroundColor(Theme.cyan)
        }
    }

    private func row(_ i: Int, _ l: Lecture) -> some View {
        let now = i == m.index, seen = store.isWatched(l.id)
        return Button { if !now || m.problem != nil { m.play(i) } } label: {
            HStack(spacing: 12) {
                AsyncImage(url: URL(string: "https://i.ytimg.com/vi/\(l.id)/mqdefault.jpg")) { $0.resizable().scaledToFill() } placeholder: { Theme.codeBG }
                    .frame(width: 104, height: 58).clipShape(RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 4) {
                    Text(l.title).font(.subheadline.weight(now ? .bold : .regular)).lineLimit(3).multilineTextAlignment(.leading)
                    if now { Text("تشتغل الحين").font(.caption).foregroundColor(Theme.cyan) }
                }
                Spacer(minLength: 0)
                if seen { Image(systemName: "checkmark.circle.fill").foregroundColor(Theme.ok).accessibilityLabel("مشاهدة") }
            }
            .padding(10)
            .background(now ? Theme.cyan.opacity(0.16) : Theme.card, in: RoundedRectangle(cornerRadius: 13))
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

// MARK: صفحة يوتيوب داخل التطبيق، للفيديوهات اللي أصحابها يمنعون المشغل

struct PageLink: Identifiable { let url: URL; var id: String { url.absoluteString } }

struct SafariPage: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let v = SFSafariViewController(url: url)
        v.preferredControlTintColor = UIColor(Theme.cyan)
        v.preferredBarTintColor = UIColor(Theme.deep)
        return v
    }
    func updateUIViewController(_ v: SFSafariViewController, context: Context) {}
}

// MARK: الدوران: التطبيق طولي، وبس المشغل يصير بالعرض

@MainActor
enum Orientation {
    static var mask: UIInterfaceOrientationMask = .portrait
    private static var scene: UIWindowScene? { UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first }

    static func allowLandscape(_ on: Bool) {
        mask = on ? .allButUpsideDown : .portrait
        if on { refresh() } else { rotate(.portrait) }
    }
    static func rotate(_ m: UIInterfaceOrientationMask) {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return }
        refresh()
        scene?.requestGeometryUpdate(.iOS(interfaceOrientations: m)) { _ in }
    }
    private static func refresh() {
        scene?.windows.forEach { $0.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations() }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ a: UIApplication, supportedInterfaceOrientationsFor w: UIWindow?) -> UIInterfaceOrientationMask {
        UIDevice.current.userInterfaceIdiom == .pad ? .all : Orientation.mask
    }
}

#if DEBUG
enum DebugLog {
    static func add(_ s: String) {
        let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("player.txt")
        let old = (try? String(contentsOf: u, encoding: .utf8)) ?? ""
        try? (old + s.replacingOccurrences(of: "\n", with: " ") + "\n").write(to: u, atomically: true, encoding: .utf8)
    }
}
#endif
