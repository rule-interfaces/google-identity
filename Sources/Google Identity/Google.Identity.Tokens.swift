public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Google.Identity {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Tokens: Tokens.Interface, Sendable {
        public protocol Interface {
            func create(_ grant: Google.Identity.Token.Grant) async throws(Google.Identity.Failure) -> Google.Identity.Token
        }
    }
}

extension Google.Identity.Tokens: HTTP.Interface {}
