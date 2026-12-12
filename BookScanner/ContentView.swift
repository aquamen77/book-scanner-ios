import SwiftUI
import WebKit

struct ContentView: View {
    var body: some View {
        WebView()
            .ignoresSafeArea()
    }
}

struct WebView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.userContentController.add(context.coordinator, name: "AndroidBridge")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        context.coordinator.webView = webView

        // The web app calls AndroidBridge.saveBase64(...); on iOS we bridge
        // that to a native message handler with the same name.
        let bridgeJS = """
        window.AndroidBridge = {
          saveBase64: function(filename, mimeType, base64) {
            window.webkit.messageHandlers.AndroidBridge.postMessage(
              {filename: filename, mimeType: mimeType, base64: base64});
          }
        };
        """
        let script = WKUserScript(source: bridgeJS, injectionTime: .atDocumentStart,
                                  forMainFrameOnly: true)
        config.userContentController.addUserScript(script)

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        weak var webView: WKWebView?

        func userContentController(_ controller: WKUserContentController,
                                   didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any],
                  let filename = body["filename"] as? String,
                  let base64 = body["base64"] as? String,
                  let data = Data(base64Encoded: base64) else { return }

            let safeName = filename.isEmpty ? "scan" : filename
            let fileURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(safeName)
            do {
                try data.write(to: fileURL)
                DispatchQueue.main.async {
                    let picker = UIDocumentPickerViewController(forExporting: [fileURL])
                    UIApplication.shared.connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        .first?.windows.first?.rootViewController?
                        .present(picker, animated: true)
                }
            } catch {
                print("Save failed: \(error)")
            }
        }
    }
}
