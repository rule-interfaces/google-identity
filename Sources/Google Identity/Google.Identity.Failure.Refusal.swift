import Byte
public import Coder
public import HTTP
public import HTTP_Router
import IETF_RFC_8259
public import IETF_RFC_9110

extension Google.Identity.Failure {
    @frozen public struct Refusal {
        public init() {}
    }
}

extension Google.Identity.Failure.Refusal: Coding {
    public typealias Input = HTTP.Router.Response

    public typealias Output = Google.Identity.Failure

    public typealias Buffer = HTTP.Router.Response

    public typealias Failure = HTTP.Router.Error

    public typealias Body = Never

    public func parse(_ input: inout HTTP.Router.Response) throws(HTTP.Router.Error) -> Google.Identity.Failure {
        guard input.status.isClientError || input.status.isServerError else { throw .mismatch }
        guard let content = input.content else { throw .malformed }
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(content)
        } catch {
            throw .malformed
        }
        guard let error = value.object?["error"] else { throw .malformed }
        let words: Google.Identity.Error
        if let reason = error.string {
            words = .init(reason: reason, message: value["error_description"]?.string ?? "")
        } else if error.object != nil {
            words = .init(reason: error["errors"]?.array?.first?["reason"]?.string ?? "", message: error["message"]?.string ?? "")
        } else {
            throw .malformed
        }
        input.content = nil
        return .refused(words, input.status)
    }

    public func serialize(_ output: Google.Identity.Failure, into buffer: inout HTTP.Router.Response) throws(HTTP.Router.Error) {
        guard case .refused(let words, let status) = output else { throw .unprintable }
        let text = IETF.RFC.`8259`.Encode.encode(
            .object(
                .init([
                    (
                        "error",
                        .object(
                            .init([
                                ("message", .string(words.message)),
                                ("errors", .array([.object(.init([("reason", .string(words.reason))]))])),
                            ])
                        )
                    )
                ])
            )
        )
        buffer.status = status
        buffer.headers.remove(.contentType)
        buffer.headers.append(HTTP.Field(name: .contentType, value: .init(unchecked: "application/json")))
        buffer.content = text.map(Byte.init(bitPattern:))
    }
}

extension Google.Identity.Failure.Refusal: Swift.Equatable {}
extension Google.Identity.Failure.Refusal: Swift.Hashable {}
