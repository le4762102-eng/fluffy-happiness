import SwiftUI
import WebKit
import AVFoundation

@main struct SongNhacApp: App {
  init() {
    try? AVAudioSession.sharedInstance().setCategory(.playback)
  }
  var body: some Scene { WindowGroup { Web().ignoresSafeArea() } }
}

struct Web: UIViewRepresentable {
  func makeCoordinator() -> Saver { Saver() }
  func makeUIView(context: Context) -> WKWebView {
    let cfg = WKWebViewConfiguration()
    cfg.allowsInlineMediaPlayback = true
    cfg.userContentController.add(context.coordinator, name: "save")
    let w = WKWebView(frame: .zero, configuration: cfg)
    if let u = Bundle.main.url(forResource: "index", withExtension: "html") {
      w.loadFileURL(u, allowingReadAccessTo: u.deletingLastPathComponent())
    }
    return w
  }
  func updateUIView(_ v: WKWebView, context: Context) {}
}

final class Saver: NSObject, WKScriptMessageHandler {
  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
    guard let d = m.body as? [String: String], let name = d["name"],
          let data = Data(base64Encoded: d["data"] ?? "") else { return }
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    guard (try? data.write(to: url)) != nil, let view = m.webView,
          let root = view.window?.rootViewController else { return }
    let sheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
    sheet.popoverPresentationController?.sourceView = view
    root.present(sheet, animated: true)
  }
}
