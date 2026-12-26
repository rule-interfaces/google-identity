public import Form

extension Google.Identity.Token.Grant {
    @frozen public enum Kind: String, Hashable {
        case code = "authorization_code"
        case refresh = "refresh_token"
        case assertion = "urn:ietf:params:oauth:grant-type:jwt-bearer"
    }
}

extension Google.Identity.Token.Grant.Kind: Form.Coded {}
