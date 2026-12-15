extension Google.Identity {
    @frozen public struct Error: Hashable, Sendable {
        public var reason: String
        public var message: String

        public init(reason: String, message: String = "") {
            self.reason = reason
            self.message = message
        }
    }
}
