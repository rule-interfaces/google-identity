#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Form
    import Google_Identity
    import HTTP_Router
    import IETF_RFC_3986
    import OpenID_Connect_Core
    import Testing

    extension Allocations {
        @Test
        func `Routes, a consent's address and the claims`() throws {
            Self.record("Google.Identity.Metadata.Token.route", expected: 3) { Benchmark.consume(Google.Identity.Metadata.Token.route) }
            Self.record("Google.Identity.Tokens.Create.route", expected: 1) { Benchmark.consume(Google.Identity.Tokens.Create.route) }
            Self.record("Google.Identity.Users.Me.route", expected: 2) { Benchmark.consume(Google.Identity.Users.Me.route) }

            let consent = Google.Identity.Consent(
                Google.Identity.Credential(id: "client-invented", secret: "secret-invented"),
                redirect: IETF.RFC.`3986`.URI(unchecked: "https://site.example/back"),
                state: "s"
            )
            Self.record("Google.Identity.Consent.address", expected: 15) {
                do throws(Form.Error) { Benchmark.consume(try consent.address) } catch {}
            }

            let claims = try OpenID.Connect.Core.Claims(json: ["sub": .string("1077")])
            Self.record("Google.Identity.Claims.serialize(_:into:)", expected: 5) {
                var response = HTTP.Router.Response(status: .ok, headers: [], content: nil)
                do throws(HTTP.Router.Error) { try Google.Identity.Claims().serialize(claims, into: &response) } catch {}
                Benchmark.consume(response)
            }
        }
    }
#endif
