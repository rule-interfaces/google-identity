import Byte
import Google_Identity
import Google_Identity_Test_Support
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_3986
import IETF_RFC_6750
import IETF_RFC_7636
import IETF_RFC_9110
import Interface
import OpenID_Connect_Core
import Testing

@Suite
struct `Google.Identity.API Tests` {
    static func response(_ status: IETF.RFC.`9110`.Status, _ json: String) -> HTTP.Router.Response {
        HTTP.Router.Response(status: status, headers: [], content: [Byte](utf8: json))
    }
}

extension `Google.Identity.API Tests` {
    @Test
    func `a token is asked for with the grant as a form`() throws {
        let call = Google.Identity.API.Call.tokens(.create(.refresh("kept", credential: .invented)))
        let request = try Google.Identity.API.router.request(for: call)

        #expect(request.method == .post)
        #expect(request.target.reference == "/token")
        #expect(text(request.content) == "grant_type=refresh_token&refresh_token=kept&client_id=client-invented&client_secret=secret-invented")
        #expect(try Google.Identity.API.Laws.reads(call))
    }

    @Test
    func `the signed-in user is read at userinfo with the bearer`() throws {
        let call = Google.Identity.API.Call.users(.me(access: try IETF.RFC.`6750`.Bearer(token: "at-1")))
        let request = try Google.Identity.API.router.request(for: call)

        #expect(request.method == .get)
        #expect(request.target.reference == "/v1/userinfo")
        #expect(try Google.Identity.API.Laws.reads(call))
        #expect(try Google.Identity.API.address(of: call).value == "https://openidconnect.googleapis.com/v1/userinfo")
    }

    @Test
    func `a token call goes to OAuth's origin`() throws {
        let call = Google.Identity.API.Call.tokens(.create(.refresh("kept", credential: .invented)))
        #expect(try Google.Identity.API.address(of: call).value == "https://oauth2.googleapis.com/token")
    }

    @Test
    func `the consent address for a login asks for openid, email and profile`() throws {
        let consent = Google.Identity.Consent(.invented, redirect: IETF.RFC.`3986`.URI(unchecked: "https://site.example/back"), state: "s 1")

        #expect(
            try consent.address.value
                == "https://accounts.google.com/o/oauth2/v2/auth?client_id=client-invented"
                + "&redirect_uri=https%3A%2F%2Fsite.example%2Fback&response_type=code"
                + "&scope=openid+email+profile&access_type=online&prompt=select_account"
                + "&include_granted_scopes=false&state=s+1"
        )
    }

    @Test
    func `a login with PKCE carries the challenge in the consent and the verifier in the grant`() throws {
        let verifier = try IETF.RFC.`7636`.Code.Verifier("dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk")
        let consent = Google.Identity.Consent(
            .invented,
            redirect: IETF.RFC.`3986`.URI(unchecked: "https://site.example/back"),
            state: "s",
            challenge: IETF.RFC.`7636`.Code.Challenge(verifier: verifier)
        )
        let call = Google.Identity.API.Call.tokens(
            .create(.code("c", redirect: IETF.RFC.`3986`.URI(unchecked: "https://site.example/back"), credential: .invented, verifier: verifier))
        )
        let request = try Google.Identity.API.router.request(for: call)

        #expect(try consent.address.value.hasSuffix("&state=s&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256"))
        #expect(text(request.content).hasSuffix("&code_verifier=dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"))
        #expect(try Google.Identity.API.Laws.reads(call))
    }

    @Test
    func `Google's email_verified given as text is read as a boolean`() throws {
        var response = Self.response(.ok, #"{"sub":"1077","email":"ada@example.org","email_verified":"true","name":"Ada"}"#)
        let claims = try Google.Identity.Claims().parse(&response)

        #expect(claims.subject.text == "1077")
        #expect(claims.email.confirmed?.address == "ada@example.org")
        var refused = Self.response(.ok, #"{"sub":"1077","email":"ada@example.org","email_verified":"false"}"#)
        #expect(try Google.Identity.Claims().parse(&refused).email.confirmed == nil)
    }

    @Test
    func `claims read back from the response they write`() throws {
        var source = Self.response(.ok, #"{"sub":"1077","email":"ada@example.org","email_verified":true}"#)
        let claims = try Google.Identity.Claims().parse(&source)
        var written = HTTP.Router.Response(status: .ok, headers: [], content: nil)
        try Google.Identity.Claims().serialize(claims, into: &written)
        #expect(try Google.Identity.Claims().parse(&written) == claims)
    }

    @Test
    func `a refusal reads Google's OAuth error`() throws {
        var response = Self.response(.badRequest, #"{"error":"invalid_grant","error_description":"Token has been expired or revoked."}"#)
        #expect(
            try Google.Identity.Failure.refusal.parse(&response)
                == .refused(.init(reason: "invalid_grant", message: "Token has been expired or revoked."), .badRequest)
        )
    }
}

extension `Google.Identity.API Tests` {
    @Test
    func `a failure to reach or to read Google names which it was`() {
        #expect(Google.Identity.Failure.unreachable(HTTP.Router.Error.mismatch) == .unreachable)
        #expect(Google.Identity.Failure.unreadable(.malformed) == .unreadable)
    }

    @Test
    func `a refusal without its words reads as empty words`() throws {
        var oauth = Self.response(.badRequest, #"{"error":"invalid_grant"}"#)
        var api = Self.response(.unauthorized, #"{"error":{}}"#)

        #expect(try Google.Identity.Failure.refusal.parse(&oauth) == .refused(.init(reason: "invalid_grant"), .badRequest))
        #expect(try Google.Identity.Failure.refusal.parse(&api) == .refused(.init(reason: ""), .unauthorized))
        var server = Self.response(.serviceUnavailable, #"{"error":{"message":"later"}}"#)
        #expect(try Google.Identity.Failure.refusal.parse(&server) == .refused(.init(reason: "", message: "later"), .serviceUnavailable))
    }

    @Test
    func `an API refusal reads back from the response it writes`() throws {
        let refused = Google.Identity.Failure.refused(.init(reason: "authError", message: "Invalid Credentials"), .unauthorized)
        var written = HTTP.Router.Response(status: .ok, headers: [], content: nil)
        try Google.Identity.Failure.refusal.serialize(refused, into: &written)

        #expect(written.status == .unauthorized)
        #expect(try Google.Identity.Failure.refusal.parse(&written) == refused)
        #expect(throws: HTTP.Router.Error.unprintable) {
            try Google.Identity.Failure.refusal.serialize(.unreachable, into: &written)
        }
    }

    @Test
    func `a token gives its access as a bearer, when it can be one`() {
        #expect(Google.Identity.Token(access: "at-1").bearer?.token == "at-1")
        #expect(Google.Identity.Token(access: "not a bearer").bearer == nil)
    }

    @Test
    func `the served userinfo answers with the claims`() async throws {
        var source = Self.response(.ok, #"{"sub":"1077","email":"ada@example.org","email_verified":true}"#)
        let claims = try Google.Identity.Claims().parse(&source)
        let api = Google.Identity.API(
            tokens: Google.Identity.Tokens(create: { _ throws(Google.Identity.Failure) in throw .unreachable }),
            users: Google.Identity.Users(me: { _ throws(Google.Identity.Failure) in claims })
        )
        let call = Google.Identity.API.Call.users(.me(access: try IETF.RFC.`6750`.Bearer(token: "at-1")))
        var response = await Google.Identity.API.served(api)(try Google.Identity.API.router.request(for: call))

        #expect(try Google.Identity.Claims().parse(&response) == claims)
    }
}

extension `Google.Identity.API Tests` {
    @Test
    func `a call of each nested interface is read back by its own router`() throws {
        let access = try IETF.RFC.`6750`.Bearer(token: "at-1")

        #expect(try Google.Identity.Metadata.Laws.reads(.token()))
        #expect(try Google.Identity.Tokens.Laws.reads(.create(.refresh("kept", credential: .invented))))
        #expect(try Google.Identity.Users.Laws.reads(.me(access: access)))
    }

    @Test
    func `the signed-in user read through the transport is what the implementation answers`() async throws {
        var source = Self.response(.ok, #"{"sub":"1077","email":"ada@example.org","email_verified":true}"#)
        let claims = try Google.Identity.Claims().parse(&source)
        let api = Google.Identity.API(
            tokens: Google.Identity.Tokens(create: { _ throws(Google.Identity.Failure) in throw .unreachable }),
            users: Google.Identity.Users(me: { _ throws(Google.Identity.Failure) in claims })
        )
        let users = Interface.Path<Google.Identity.API, Google.Identity.API>.root.appending(Google.Identity.API.Structure.users.self)
        let access = try IETF.RFC.`6750`.Bearer(token: "at-1")

        #expect(await Google.Identity.API.Laws.answers(Google.Identity.Users.Me.self, .init(access: access), at: users, as: api))
    }
}
