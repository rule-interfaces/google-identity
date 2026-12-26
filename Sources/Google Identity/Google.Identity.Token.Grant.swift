import Coder_Macros
public import Form
public import Form_Macros
public import IETF_RFC_3986
public import IETF_RFC_7636

extension Google.Identity.Token {
    @Form(keys: .snake)
    @frozen public struct Grant: Form.Coded, Hashable {
        @Named("grant_type")
        public var kind: Kind
        public var code: String?
        public var redirectUri: IETF.RFC.`3986`.URI?
        public var refreshToken: String?
        @Named("client_id")
        public var client: String?
        @Named("client_secret")
        public var secret: String?
        @Named("code_verifier")
        public var verifier: String?
        public var assertion: String?

        public init(
            kind: Kind,
            code: String?,
            redirectUri: IETF.RFC.`3986`.URI?,
            refreshToken: String?,
            client: String?,
            secret: String?,
            verifier: String? = nil,
            assertion: String? = nil
        ) {
            self.kind = kind
            self.code = code
            self.redirectUri = redirectUri
            self.refreshToken = refreshToken
            self.client = client
            self.secret = secret
            self.verifier = verifier
            self.assertion = assertion
        }
    }
}

extension Google.Identity.Token.Grant {
    public static func code(
        _ code: String,
        redirect: IETF.RFC.`3986`.URI,
        credential: Google.Identity.Credential,
        verifier: IETF.RFC.`7636`.Code.Verifier? = nil
    ) -> Self {
        Self(
            kind: .code,
            code: code,
            redirectUri: redirect,
            refreshToken: nil,
            client: credential.id,
            secret: credential.secret,
            verifier: verifier?.parameters.first?.value
        )
    }

    public static func refresh(_ token: String, credential: Google.Identity.Credential) -> Self {
        Self(kind: .refresh, code: nil, redirectUri: nil, refreshToken: token, client: credential.id, secret: credential.secret)
    }

    public static func assertion(_ token: String) -> Self {
        Self(kind: .assertion, code: nil, redirectUri: nil, refreshToken: nil, client: nil, secret: nil, assertion: token)
    }
}
