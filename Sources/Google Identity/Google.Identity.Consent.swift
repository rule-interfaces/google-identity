import Coder_Macros
public import Form
public import Form_Macros
public import IETF_RFC_3986
public import IETF_RFC_7636

extension Google.Identity {
    @Form(keys: .snake)
    @frozen public struct Consent: Form.Coded, Sendable, Hashable {
        public var clientId: String
        public var redirectUri: IETF.RFC.`3986`.URI
        @Named("response_type")
        public var response: String
        public var scope: String
        @Named("access_type")
        public var access: String
        public var prompt: String
        public var includeGrantedScopes: Bool
        public var state: String
        @Named("code_challenge")
        public var challenge: String?
        @Named("code_challenge_method")
        public var method: String?

        public init(
            clientId: String,
            redirectUri: IETF.RFC.`3986`.URI,
            response: String,
            scope: String,
            access: String,
            prompt: String,
            includeGrantedScopes: Bool,
            state: String,
            challenge: String? = nil,
            method: String? = nil
        ) {
            self.clientId = clientId
            self.redirectUri = redirectUri
            self.response = response
            self.scope = scope
            self.access = access
            self.prompt = prompt
            self.includeGrantedScopes = includeGrantedScopes
            self.state = state
            self.challenge = challenge
            self.method = method
        }
    }
}

extension Google.Identity.Consent {
    public init(
        _ credential: Google.Identity.Credential,
        redirect: IETF.RFC.`3986`.URI,
        state: String,
        scope: String = Google.Identity.scope,
        access: Access = .online,
        prompt: Prompt = .selectAccount,
        challenge: IETF.RFC.`7636`.Code.Challenge? = nil
    ) {
        self.init(
            clientId: credential.id,
            redirectUri: redirect,
            response: "code",
            scope: scope,
            access: access.rawValue,
            prompt: prompt.rawValue,
            includeGrantedScopes: false,
            state: state,
            challenge: challenge?.description,
            method: challenge?.method.description
        )
    }

    public var address: IETF.RFC.`3986`.URI {
        get throws(Form.Error) {
            IETF.RFC.`3986`.URI(unchecked: "https://accounts.google.com/o/oauth2/v2/auth?" + (try Self.fields.text(self)))
        }
    }
}
