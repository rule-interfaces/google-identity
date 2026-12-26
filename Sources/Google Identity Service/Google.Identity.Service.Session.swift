#if Service
    import Cardinal
    public import Clock_Concurrency
    public import Google_Identity
    public import IETF_RFC_6750
    public import Time

    extension Google.Identity.Service {
        public actor Session {
            let clock: Clock.Wall
            let ask: @Sendable (Time.Instant) async throws(Google.Identity.Failure) -> Google.Identity.Token
            var held: Held?
            var asking: Task<Result<IETF.RFC.`6750`.Bearer, Google.Identity.Failure>, Never>?

            public init(
                clock: Clock.Wall,
                asking ask: @escaping @Sendable (_ now: Time.Instant) async throws(Google.Identity.Failure) -> Google.Identity.Token
            ) {
                self.clock = clock
                self.ask = ask
            }

            isolated deinit { asking?.cancel() }
        }
    }

    extension Google.Identity.Service.Session {
        public static let margin: Duration = .seconds(225)

        public init(_ account: Google.Identity.Service.Account, scope: String, subject: String? = nil, over tokens: Google.Identity.Tokens, clock: Clock.Wall) {
            self.init(clock: clock) { now throws(Google.Identity.Failure) in
                let assertion: String
                do throws(Google.Identity.Service.Account.Error) {
                    assertion = try account.assertion(scope: scope, subject: subject, at: now).jws.description
                } catch {
                    throw .unsigned
                }
                return try await tokens.create(.assertion(assertion))
            }
        }

        public init(over metadata: Google.Identity.Metadata, clock: Clock.Wall) {
            self.init(clock: clock) { _ throws(Google.Identity.Failure) in try await metadata.token() }
        }

        public func access() async throws(Google.Identity.Failure) -> IETF.RFC.`6750`.Bearer {
            let now = clock.now
            if let held, now < held.end - Self.margin { return held.bearer }
            let asking = self.asking ?? begin(at: now)
            do throws(Google.Identity.Failure) {
                return try await asking.value.get()
            } catch {
                guard let held, clock.now < held.end else { throw error }
                return held.bearer
            }
        }

        private func begin(at now: Time.Instant) -> Task<Result<IETF.RFC.`6750`.Bearer, Google.Identity.Failure>, Never> {
            let task = Task { await renew(at: now) }
            asking = task
            return task
        }

        private func renew(at now: Time.Instant) async -> Result<IETF.RFC.`6750`.Bearer, Google.Identity.Failure> {
            defer { asking = nil }
            do throws(Google.Identity.Failure) {
                let token = try await ask(now)
                guard let bearer = token.bearer else { throw .unreadable }
                held = Held(bearer: bearer, end: now + .seconds(min(Int(clamping: token.expiry ?? .zero), 43_200)))
                return .success(bearer)
            } catch {
                return .failure(error)
            }
        }
    }

    extension Google.Identity.Service.Session: CustomReflectable {
        nonisolated public var customMirror: Mirror { Mirror(self, children: [:]) }
    }
#endif
