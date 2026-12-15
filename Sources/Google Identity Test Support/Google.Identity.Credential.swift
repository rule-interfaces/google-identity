public import Google_Identity

extension Google.Identity.Credential {
    public static var invented: Self { Self(id: "client-invented", secret: "secret-invented") }
}
