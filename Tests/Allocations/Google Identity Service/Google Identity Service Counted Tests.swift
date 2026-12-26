#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Identity
    import Google_Identity_Service
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `A session that holds its token gives it without an allocation`() async throws {
            let clock = Clock.Wall(fixed: Time.Instant(secondsSinceUnixEpoch: 1_798_000_000))
            let session = Google.Identity.Service.Session(clock: clock) { _ throws(Google.Identity.Failure) in .init(access: "at-1", expiry: 3_600) }
            _ = try await session.access()
            await Self.record("Google.Identity.Service.Session.access()", expected: 0) {
                do throws(Google.Identity.Failure) { Benchmark.consume(try await session.access()) } catch {}
            }

            let metadata = Google.Identity.Metadata(token: { _ throws(Google.Identity.Failure) in .init(access: "at-1", expiry: 3_600) })
            Self.record("Google.Identity.Service.Session.init(over:clock:)", expected: 2) {
                Benchmark.consume(Google.Identity.Service.Session(over: metadata, clock: clock))
            }
        }
    }
#endif
