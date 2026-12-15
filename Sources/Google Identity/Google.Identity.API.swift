public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
public import IETF_RFC_3986
public import Interface

extension Google.Identity {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var tokens: Google.Identity.Tokens { get }
            var users: Google.Identity.Users { get }
        }
    }
}

extension Google.Identity.API: HTTP.Interface {}

extension Google.Identity.API {
    public static func address(of call: Call) throws(HTTP.Router.Error) -> IETF.RFC.`3986`.URI {
        guard let reference = try router.request(for: call).target.reference else { throw .unprintable }
        do {
            return try Google.Identity.origin(serving: reference).resolve(reference)
        } catch {
            throw .unprintable
        }
    }
}
