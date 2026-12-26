#if Service
    import Byte
    import Clock_Concurrency
    import Google_Identity
    import Google_Identity_Service
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_7519
    import IETF_RFC_9110
    import Synchronization
    import Testing
    import Time

    @Suite
    struct `Google.Identity.Service.Session Tests` {
        typealias Session = Google.Identity.Service.Session

        actor Stub {
            var asked = 0
            var refusing = false
            var open = true
            var waiting: [CheckedContinuation<Void, Never>] = []
            var arrivals: [CheckedContinuation<Void, Never>] = []

            func close() { open = false }

            func refuse() { refusing = true }

            func answer() {
                open = true
                for call in waiting { call.resume() }
                waiting = []
            }

            func arrival() async {
                guard waiting.isEmpty else { return }
                await withCheckedContinuation { arrivals.append($0) }
            }

            func token() async throws(Google.Identity.Failure) -> Google.Identity.Token {
                asked += 1
                let number = asked
                if !open {
                    await withCheckedContinuation {
                        waiting.append($0)
                        for arrival in arrivals { arrival.resume() }
                        arrivals = []
                    }
                }
                if refusing { throw .refused(.init(reason: "invalid_grant"), .badRequest) }
                return .init(access: "at-\(number)", expiry: 3_600)
            }
        }

        final class Moment: Sendable {
            // SAFETY: the clock is read by synchronous code; the test alone moves it, between its calls.
            private let state = Mutex<(seconds: Int64, reads: Int, awaited: (reads: Int, continuation: CheckedContinuation<Void, Never>)?)>((1_798_000_000, 0, nil))

            var clock: Clock.Wall {
                Clock.Wall(read: { [self] in
                    let (seconds, reached) = state.withLock { state in
                        state.reads += 1
                        guard let awaited = state.awaited, state.reads >= awaited.reads else { return (state.seconds, nil as CheckedContinuation<Void, Never>?) }
                        state.awaited = nil
                        return (state.seconds, awaited.continuation)
                    }
                    reached?.resume()
                    return Time.Instant(secondsSinceUnixEpoch: seconds)
                })
            }

            func read(times: Int, after start: () -> Void) async {
                await withCheckedContinuation { continuation in
                    state.withLock { $0.awaited = ($0.reads + times, continuation) }
                    start()
                }
            }

            func pass(_ more: Int64) { state.withLock { $0.seconds += more } }
        }
    }

    extension `Google.Identity.Service.Session Tests` {
        @Test
        func `the signed assertion is exchanged at the token address`() async throws {
            let account = try `Google.Identity.Service.Account Tests`.account()
            // SAFETY: the answering closure is synchronous; the lock is held for one append or read.
            let sent = Mutex<[Google.Identity.Token.Grant]>([])
            let tokens = Google.Identity.Tokens(create: { input throws(Google.Identity.Failure) in
                sent.withLock { $0.append(input.grant) }
                return .init(access: "ya29.c.invented", expiry: 3_599)
            })
            let session = Session(account, scope: "a", over: tokens, clock: .init(fixed: `Google.Identity.Service.Account Tests`.moment))

            #expect(try await session.access().token == "ya29.c.invented")
            #expect(try await session.access().token == "ya29.c.invented")
            let grant = try #require(sent.withLock { $0.count == 1 ? $0.first : nil })
            let assertion = try account.assertion(scope: "a", at: `Google.Identity.Service.Account Tests`.moment).rawValue
            #expect(grant == .assertion(assertion))

            let call = Google.Identity.API.Call.tokens(.create(grant))
            let request = try Google.Identity.API.router.request(for: call)
            #expect(request.method == .post)
            #expect(try Google.Identity.API.address(of: call).value == "https://oauth2.googleapis.com/token")
            #expect(request.headers[.contentType].map(\.text) == ["application/x-www-form-urlencoded"])
            #expect(text(request.content) == "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=\(assertion)")
        }

        @Test
        func `a refused exchange gives Google's words, is asked again, and shows no key`() async throws {
            let account = try `Google.Identity.Service.Account Tests`.account()
            let stub = Stub()
            await stub.refuse()
            let tokens = Google.Identity.Tokens(create: { _ throws(Google.Identity.Failure) in try await stub.token() })
            let session = Session(account, scope: "a", over: tokens, clock: Moment().clock)

            for _ in 0..<2 {
                await #expect(throws: Google.Identity.Failure.refused(.init(reason: "invalid_grant"), .badRequest)) {
                    try await session.access()
                }
            }
            #expect(await stub.asked == 2)
            var shown = String(describing: session) + String(reflecting: session)
            dump(session, to: &shown)
            #expect(!shown.contains("PRIVATE") && !shown.contains("modulus") && !shown.contains("exponent"))
        }

        @Test
        func `a token is asked again before its end, once for all calls that wait`() async throws {
            let stub = Stub()
            let moment = Moment()
            let session = Session(clock: moment.clock) { _ throws(Google.Identity.Failure) in try await stub.token() }

            #expect(try await session.access().token == "at-1")
            moment.pass(3_600 - 226)
            #expect(try await session.access().token == "at-1")
            #expect(await stub.asked == 1)

            moment.pass(1)
            await stub.close()
            var calls: [Task<String, any Swift.Error>] = []
            await moment.read(times: 8) {
                calls = (0..<8).map { _ in Task { try await session.access().token } }
            }
            await stub.arrival()
            await stub.answer()
            for call in calls { #expect(try await call.value == "at-2") }
            #expect(await stub.asked == 2)
        }

        @Test
        func `a caller that gives up takes the token from no other`() async throws {
            let stub = Stub()
            await stub.close()
            let session = Session(clock: Moment().clock) { _ throws(Google.Identity.Failure) in try await stub.token() }
            let first = Task { try await session.access().token }
            await stub.arrival()
            let second = Task { try await session.access().token }
            first.cancel()
            await stub.answer()

            #expect(try await second.value == "at-1")
            #expect(await stub.asked == 1)
        }

        @Test
        func `a renewal that fails leaves the old token in use until its end`() async throws {
            let stub = Stub()
            let moment = Moment()
            let session = Session(clock: moment.clock) { _ throws(Google.Identity.Failure) in try await stub.token() }
            _ = try await session.access()
            await stub.refuse()

            moment.pass(3_500)
            #expect(try await session.access().token == "at-1")
            moment.pass(100)
            await #expect(throws: Google.Identity.Failure.self) { try await session.access() }
        }

        @Test
        func `a program at Google takes its token from the metadata server`() async throws {
            let metadata = Google.Identity.Metadata(token: { _ throws(Google.Identity.Failure) in .init(access: "at-m", expiry: 3_600) })
            #expect(try await Session(over: metadata, clock: Moment().clock).access().token == "at-m")
        }

        @Test
        func `a token that no header can carry is unreadable`() async {
            let session = Session(clock: Moment().clock) { _ throws(Google.Identity.Failure) in .init(access: "two words", expiry: 3_600) }
            await #expect(throws: Google.Identity.Failure.unreadable) { try await session.access() }
        }
    }
#endif
