#if Service
    public import Byte
    public import Google_Identity
    public import IETF_RFC_5321
    import IETF_RFC_8259
    public import Signature

    extension Google.Identity.Service {
        public struct Account: Hashable, Sendable {
            public let email: IETF.RFC.`5321`.EmailAddress

            public let identifier: String

            public let project: String?

            let key: Signature.RSA.Key

            public init(email: IETF.RFC.`5321`.EmailAddress, identifier: String, project: String? = nil, key: Signature.RSA.Key) {
                self.email = email
                self.identifier = identifier
                self.project = project
                self.key = key
            }
        }
    }

    extension Google.Identity.Service.Account {
        public static let lifetime: Duration = .seconds(3_600)

        public init(file content: [Byte]) throws(Error) {
            let file: IETF.RFC.`8259`.Value
            do throws(IETF.RFC.`8259`.Error) {
                file = try IETF.RFC.`8259`.Decode.parse(content)
            } catch {
                throw .malformed
            }
            guard file.object != nil else { throw .malformed }
            func text(_ name: String) throws(Error) -> String {
                guard let text = file[name]?.string, !text.isEmpty else { throw .missing(name) }
                return text
            }
            guard try text("type") == "service_account" else { throw .kind }
            let key: Signature.RSA.Key
            let armoured = try text("private_key")
            do throws(Signature.RSA.Key.Error) {
                key = try Signature.RSA.Key(pem: armoured)
            } catch {
                throw .key
            }
            let email: IETF.RFC.`5321`.EmailAddress
            let address = try text("client_email")
            do throws(IETF.RFC.`5321`.EmailAddress.Error) {
                email = try IETF.RFC.`5321`.EmailAddress(address)
            } catch {
                throw .email
            }
            self.init(email: email, identifier: try text("private_key_id"), project: file["project_id"]?.string, key: key)
        }
    }

    extension Google.Identity.Service.Account: CustomStringConvertible {
        public var description: String { "Google.Identity.Service.Account(\(email.address), key: redacted)" }
    }

    extension Google.Identity.Service.Account: CustomDebugStringConvertible {
        public var debugDescription: String { description }
    }

    extension Google.Identity.Service.Account: CustomReflectable {
        public var customMirror: Mirror { Mirror(self, children: ["email": email.address]) }
    }
#endif
