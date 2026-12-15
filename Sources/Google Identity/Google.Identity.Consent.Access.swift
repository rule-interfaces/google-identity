extension Google.Identity.Consent {
    @frozen public enum Access: String, Hashable, Sendable {
        case online
        case offline
    }
}
