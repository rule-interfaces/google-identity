public import Cardinal
import Coder_Macros
public import IETF_RFC_6750
public import JSON
public import JSON_Macros

extension Google.Identity {
    @Coded(keys: .snake, nulls: .omitted)
    public struct Token: JSON.Coded, Sendable, Hashable {
        @Named("access_token")
        public var access: String
        @Named("refresh_token")
        public var refresh: String?
        @Named("expires_in")
        public var expiry: Cardinal?

        public init(access: String, refresh: String? = nil, expiry: Cardinal? = nil) {
            self.access = access
            self.refresh = refresh
            self.expiry = expiry
        }
    }
}

extension Google.Identity.Token {
    public var bearer: IETF.RFC.`6750`.Bearer? {
        do throws(IETF.RFC.`6750`.Bearer.Error) {
            return try IETF.RFC.`6750`.Bearer(token: access)
        } catch {
            return nil
        }
    }
}
