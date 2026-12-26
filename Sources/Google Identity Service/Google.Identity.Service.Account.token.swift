#if Service
    public import Google_Identity
    import IETF_RFC_5321
    import IETF_RFC_7515
    public import IETF_RFC_7519
    import IETF_RFC_8259
    import Signature
    public import Time

    extension Google.Identity.Service.Account {
        public func assertion(scope: String, subject: String? = nil, at now: Time.Instant) throws(Error) -> IETF.RFC.`7519`.JWT {
            let unsigned: IETF.RFC.`7515`.JWS
            do throws(IETF.RFC.`7515`.Error) {
                let header = try IETF.RFC.`7515`.Header(algorithm: "RS256", identifier: identifier, type: "JWT")
                unsigned = .init(header: header, payload: try claims(scope: scope, subject: subject, at: now).bytes)
            } catch {
                throw .unsigned
            }
            do throws(Signature.RS256.Error) {
                let signed = try unsigned.signed { input throws(Signature.RS256.Error) in try Signature.RS256.sign(message: input, key: key) }
                return try Self.token(signed)
            } catch {
                throw .unsigned
            }
        }

        private static func token(_ signed: IETF.RFC.`7515`.JWS) throws(Signature.RS256.Error) -> IETF.RFC.`7519`.JWT {
            do throws(IETF.RFC.`7519`.JWT.Error) {
                return try IETF.RFC.`7519`.JWT(signed)
            } catch {
                throw .unsigned
            }
        }

        private func claims(scope: String, subject: String?, at now: Time.Instant) throws(IETF.RFC.`7515`.Error) -> IETF.RFC.`7519`.JWT.Claims {
            do throws(IETF.RFC.`7519`.JWT.Claims.Error) {
                return try IETF.RFC.`7519`.JWT.Claims(
                    issuer: email.address,
                    subject: subject,
                    audience: [Google.Identity.oauth.value + "/token"],
                    expiration: now + Self.lifetime,
                    issued: now,
                    extensions: ["scope": .string(scope)]
                )
            } catch {
                throw .invalid("payload", reason: "holds no claims")
            }
        }
    }
#endif
