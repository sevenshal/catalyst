
import SwiftUI
import WebKit

// A SwiftUI view that wraps a WKWebView
struct WebView: UIViewRepresentable {
    let url: URL
    let script: String?

    func makeUIView(context: Context) -> WKWebView {
        let userContentController = WKUserContentController()
        
        // Inject the script if it exists
        if let script = script {
            let userScript = WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
            userContentController.addUserScript(userScript)
        }

        let configuration = WKWebViewConfiguration()
        configuration.userContentController = userContentController
        
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        context.coordinator.webView = webView
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        uiView.load(request)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: WebView
        let authService = AuthenticationService()
        var webView: WKWebView?

        init(_ parent: WebView) {
            self.parent = parent
        }
        
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url,
               url.host?.contains("accounts.google.com") == true,
               url.path.contains("/o/oauth2/"),
               !url.path.contains("/iframe") {

                decisionHandler(.cancel)
                
                authService.authenticate(with: url, callbackURLScheme: "scriptablebrowser") { result in
                    switch result {
                    case .success(_):
                        DispatchQueue.main.async {
                            self.webView?.reload()
                        }
                    case .failure(let error):
                        print("Authentication failed: \(error.localizedDescription)")
                        DispatchQueue.main.async {
                            self.webView?.goBack()
                        }
                    }
                }
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
