public import Google_Identity

extension Google.Identity.Metadata {
    public enum Laws {}
}

extension Google.Identity.Metadata.Laws {
    public static func reads(_ call: Google.Identity.Metadata.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Google.Identity.Metadata.router)
    }
}
