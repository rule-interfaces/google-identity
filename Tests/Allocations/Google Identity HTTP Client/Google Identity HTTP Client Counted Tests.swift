#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Identity
    import Google_Identity_HTTP_Client
    import HTTP
    import HTTP_Client
    import Testing

    extension Allocations {
        @Test
        func `A client that sends each call to its origin`() {
            let network = HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable }
            Self.record("Google.Identity.client(over:)", expected: 3) { Benchmark.consume(Google.Identity.client(over: network)) }
        }
    }
#endif
