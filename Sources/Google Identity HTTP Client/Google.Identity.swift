#if HTTPClient
    public import Google_Identity
    public import HTTP
    public import HTTP_Client
    import IETF_RFC_3986
    import IETF_RFC_9110

    extension Google.Identity {
        public static func client(over client: HTTP.Client) -> HTTP.Client {
            client.prepared { request throws(HTTP.Client.Error) in
                guard case .origin = request.target else { return request }
                guard let reference = request.target.reference else { throw .malformed }
                let origin = Self.origin(serving: reference)
                var request = request
                do {
                    request.target = .resource(try origin.resolve(reference))
                } catch {
                    throw .malformed
                }
                return request
            }
        }
    }
#endif
