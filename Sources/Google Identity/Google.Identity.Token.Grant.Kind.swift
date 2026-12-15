public import Form

extension Google.Identity.Token.Grant {
    @frozen public enum Kind: String, Sendable, Hashable {
        case code = "authorization_code"
        case refresh = "refresh_token"
    }
}

extension Google.Identity.Token.Grant.Kind: Form.Coded {}
