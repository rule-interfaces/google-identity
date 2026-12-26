public import HTTP
public import HTTP_Router_Interface
public import Interface

extension Google.Identity {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Metadata: Metadata.Interface, Sendable {
        public protocol Interface {
            func token() async throws(Google.Identity.Failure) -> Google.Identity.Token
        }
    }
}

extension Google.Identity.Metadata: HTTP.Interface {}
