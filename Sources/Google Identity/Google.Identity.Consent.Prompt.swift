extension Google.Identity.Consent {
    @frozen public enum Prompt: String, Hashable {
        case none
        case consent
        case selectAccount = "select_account"
    }
}
