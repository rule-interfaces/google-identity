public import HTTP
public import HTTP_Router_Interface
public import IETF_RFC_6750
public import Interface
public import OpenID_Connect_Core

extension Google.Identity {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Users: Users.Interface, Sendable {
        public protocol Interface {
            func me(access: IETF.RFC.`6750`.Bearer) async throws(Google.Identity.Failure) -> OpenID.Connect.Core.Claims
        }
    }
}

extension Google.Identity.Users: HTTP.Interface {}
