public import IETF_RFC_9110

extension Google.Identity {
    @frozen public enum Failure: Swift.Error, Hashable {
        case refused(Google.Identity.Error, IETF.RFC.`9110`.Status)
        case unreachable
        case unreadable
        case unsigned
    }
}
