public import Google_Identity

extension Google.Identity.Tokens {
    public enum Laws {}
}

extension Google.Identity.Tokens.Laws {
    public static func reads(_ call: Google.Identity.Tokens.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Google.Identity.Tokens.router)
    }
}
