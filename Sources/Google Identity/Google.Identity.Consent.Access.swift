extension Google.Identity.Consent {
    @frozen public enum Access: String, Hashable {
        case online
        case offline
    }
}
