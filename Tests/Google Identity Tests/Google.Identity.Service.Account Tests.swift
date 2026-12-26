#if Service
    import Byte
    import Google_Identity
    import Google_Identity_Service
    import IETF_RFC_5321
    import IETF_RFC_7515
    import IETF_RFC_7519
    import IETF_RFC_8017
    import Signature_Test_Support
    import Testing
    import Time

    @Suite
    struct `Google.Identity.Service.Account Tests` {
        static let invented = Result {
            var generator = SystemRandomNumberGenerator()
            return try Signature.RSA.Invented(using: &generator)
        }

        static let moment = Time.Instant(secondsSinceUnixEpoch: 1_798_000_000)

        static func file(type: String = "service_account", email: String = "robot@p.iam.gserviceaccount.com", key: String) -> [Byte] {
            let key = key.split(separator: "\n").joined(separator: #"\n"#)
            return [Byte](
                utf8: """
                    {"type":"\(type)","project_id":"p","private_key_id":"k1","private_key":"\(key)",
                    "client_email":"\(email)","token_uri":"https://oauth2.googleapis.com/token"}
                    """
            )
        }

        static func account() throws -> Google.Identity.Service.Account {
            try Google.Identity.Service.Account(file: file(key: try invented.get().pkcs8))
        }
    }

    extension `Google.Identity.Service.Account Tests` {
        @Test
        func `the key file gives the account's address, key and project`() throws {
            let account = try Self.account()

            #expect(account.email.address == "robot@p.iam.gserviceaccount.com")
            #expect(account.identifier == "k1")
            #expect(account.project == "p")
            #expect(account == .init(email: account.email, identifier: "k1", project: "p", key: try Self.invented.get().key))
        }

        @Test
        func `the assertion states Google's header and claims, and the key's public half verifies it`() throws {
            let token = try Self.account().assertion(scope: "a b", at: Self.moment)
            let claims = try IETF.RFC.`7519`.JWT.Claims(token.payload)

            #expect(token.header.algorithm == "RS256")
            #expect(token.header.type == "JWT")
            #expect(token.header.identifier == "k1")
            #expect(claims.issuer == "robot@p.iam.gserviceaccount.com")
            #expect(claims.subject == nil)
            #expect(claims.audience == ["https://oauth2.googleapis.com/token"])
            #expect(claims.issued == Self.moment)
            #expect(claims.expiration == Self.moment + .seconds(3_600))
            #expect(claims.extensions["scope"]?.string == "a b")
            #expect(
                IETF.RFC.`8017`.RSASSA.PKCS1(.sha256)
                    .verify(token.signature.map(\.bitPattern), for: token.signingInput.map(\.bitPattern), key: try Self.invented.get().key.verifier)
            )
        }

        @Test
        func `an assertion for a user of the domain names the user as its subject`() throws {
            let token = try Self.account().assertion(scope: "a", subject: "ada@example.org", at: Self.moment)
            #expect(try IETF.RFC.`7519`.JWT.Claims(token.payload).subject == "ada@example.org")
        }

        @Test
        func `a file that is no service account's key is refused with the reason`() throws {
            typealias Account = Google.Identity.Service.Account
            let key = try Self.invented.get().pkcs8

            #expect(throws: Account.Error.malformed) { try Account(file: [Byte](utf8: "not json")) }
            #expect(throws: Account.Error.malformed) { try Account(file: [Byte](utf8: "[]")) }
            #expect(throws: Account.Error.missing("type")) { try Account(file: [Byte](utf8: "{}")) }
            #expect(throws: Account.Error.missing("private_key")) { try Account(file: [Byte](utf8: #"{"type":"service_account"}"#)) }
            #expect(throws: Account.Error.kind) { try Account(file: Self.file(type: "authorized_user", key: key)) }
            #expect(throws: Account.Error.email) { try Account(file: Self.file(email: "robot", key: key)) }
            #expect(throws: Account.Error.key) { try Account(file: Self.file(key: "MIIEsecret")) }
        }

        @Test
        func `no printed account or error holds anything of the key`() throws {
            let account = try Self.account()
            var shown = String(describing: account) + String(reflecting: account)
            dump(account, to: &shown)
            let refused = #expect(throws: Google.Identity.Service.Account.Error.self) {
                try Google.Identity.Service.Account(file: Self.file(key: "MIIEsecret"))
            }
            shown += "\(try #require(refused))"
            dump(refused, to: &shown)
            let lines = try Self.invented.get().pkcs8.split(separator: "\n").filter { !$0.hasPrefix("-----") }

            #expect(shown.contains("robot@p.iam.gserviceaccount.com"))
            #expect(!lines.isEmpty && lines.allSatisfy { !shown.contains($0) })
            #expect(!shown.contains("MIIEsecret") && !shown.contains("modulus") && !shown.contains("exponent"))
        }

        @Test(
            arguments: [
                (.malformed, "the key file is not a JSON object"), (.missing("type"), "the key file has no text under 'type'"),
                (.kind, "the key file is not one of a service account"), (.email, "the key file's 'client_email' is not an address"),
                (.key, "the key file's private key is not an RSA key in PEM armour"),
                (.unsigned, "the service account's key signed no assertion"),
            ] as [(Google.Identity.Service.Account.Error, String)]
        )
        func `each error says what is wrong with the file`(error: Google.Identity.Service.Account.Error, text: String) {
            #expect(error.description == text)
        }
    }
#endif
