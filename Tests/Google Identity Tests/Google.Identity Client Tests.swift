#if HTTPClient
    import Byte
    import Google_Identity
    import Google_Identity_HTTP_Client
    import HTTP
    import HTTP_Client
    import IETF_RFC_9110
    import Testing

    @Suite
    struct `Google.Identity Client Tests` {
        @Test
        func `a call is sent to the origin that serves its path`() async throws {
            let client = Google.Identity.client(
                over: .answered { request in
                    let target = request.target.reference ?? ""
                    return IETF.RFC.`9110`.Message.Response(status: .ok, content: Array(target.utf8).map(Byte.init(bitPattern:)))
                }
            )
            func sent(_ target: String) async throws -> String {
                let response = try await client.send(.init(method: .get, target: IETF.RFC.`9110`.Target(unchecked: target)))
                return text(response.content)
            }

            #expect(try await sent("/token") == "https://oauth2.googleapis.com/token")
            #expect(try await sent("/v1/userinfo") == "https://openidconnect.googleapis.com/v1/userinfo")
            #expect(try await sent("https://site.example/back") == "https://site.example/back")
        }
    }
#endif
