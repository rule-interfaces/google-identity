import Byte
public import Coder
public import HTTP
public import HTTP_Router
internal import IETF_RFC_8259
public import IETF_RFC_9110
public import OpenID_Connect_Core

extension Google.Identity {
    @frozen public struct Claims {
        public init() {}
    }
}

extension Google.Identity.Claims: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = OpenID.Connect.Core.Claims

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> OpenID.Connect.Core.Claims {
        guard input.status.isSuccessful, let content = input.content else { throw .mismatch }
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(content)
        } catch {
            throw .malformed
        }
        guard var object = value.object else { throw .malformed }
        switch object["email_verified"]?.string {
        case "true": object["email_verified"] = .bool(true)
        case "false": object["email_verified"] = .bool(false)
        default: break
        }
        let claims: OpenID.Connect.Core.Claims
        do throws(OpenID.Connect.Core.Error) {
            claims = try OpenID.Connect.Core.Claims(json: object)
        } catch {
            throw .malformed
        }
        input.content = nil
        return claims
    }

    public func serialize(_ output: OpenID.Connect.Core.Claims, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        buffer.status = .ok
        buffer.headers.remove(.contentType)
        buffer.headers.append(HTTP.Field(name: .contentType, value: .init(unchecked: "application/json")))
        buffer.content = output.encoded().map(Byte.init(bitPattern:))
    }
}

extension Google.Identity.Claims: Swift.Equatable {}
extension Google.Identity.Claims: Swift.Hashable {}
