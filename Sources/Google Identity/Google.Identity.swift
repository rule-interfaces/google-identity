public import IETF_RFC_3986

extension Google {
    public enum Identity {}
}

extension Google.Identity {
    public static var scope: String { "openid email profile" }

    public static func origin(serving reference: String) -> IETF.RFC.`3986`.URI {
        if reference == "/token" || reference.hasPrefix("/token?") { return oauth }
        return reference.hasPrefix("/computeMetadata/") ? metadata : openid
    }

    public static var oauth: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://oauth2.googleapis.com") }

    static var metadata: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "http://metadata.google.internal") }

    static var openid: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://openidconnect.googleapis.com") }
}
