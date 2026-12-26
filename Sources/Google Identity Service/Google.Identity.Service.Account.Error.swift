#if Service
    public import Google_Identity

    extension Google.Identity.Service.Account {
        public enum Error: Swift.Error, Hashable {
            case malformed
            case missing(String)
            case kind
            case email
            case key
            case unsigned
        }
    }

    extension Google.Identity.Service.Account.Error: CustomStringConvertible {
        public var description: String {
            switch self {
            case .malformed: "the key file is not a JSON object"
            case .missing(let name): "the key file has no text under '\(name)'"
            case .kind: "the key file is not one of a service account"
            case .email: "the key file's 'client_email' is not an address"
            case .key: "the key file's private key is not an RSA key in PEM armour"
            case .unsigned: "the service account's key signed no assertion"
            }
        }
    }
#endif
