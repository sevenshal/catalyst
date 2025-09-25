
import Foundation
import AuthenticationServices

class AuthenticationService: NSObject, ASWebAuthenticationPresentationContextProviding {
    var webAuthSession: ASWebAuthenticationSession?

    func authenticate(with url: URL, callbackURLScheme: String, completion: @escaping (Result<URL, Error>) -> Void) {
        self.webAuthSession = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackURLScheme) { callbackURL, error in
            if let error = error {
                completion(.failure(error))
            } else if let callbackURL = callbackURL {
                completion(.success(callbackURL))
            } else {
                completion(.failure(NSError(domain: "com.scriptablebrowser.auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Authentication failed."])))
            }
        }

        self.webAuthSession?.presentationContextProvider = self
        self.webAuthSession?.start()
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return UIApplication.shared.windows.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
