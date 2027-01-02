public import Google_Identity

extension Google.Identity.Users {
    public enum Laws {}
}

extension Google.Identity.Users.Laws {
    public static func reads(_ call: Google.Identity.Users.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Google.Identity.Users.router)
    }
}
