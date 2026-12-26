import Google_Identity
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Testing

@Suite
struct `Google.Identity.Metadata Tests` {
    @Test
    func `a program at Google asks the metadata server, with the header it demands`() throws {
        let request = try Google.Identity.Metadata.router.request(for: .token())

        #expect(request.method == .get)
        #expect(request.target.reference == "/computeMetadata/v1/instance/service-accounts/default/token")
        #expect(request.headers[.init(unchecked: "Metadata-Flavor")].map(\.text) == ["Google"])
        #expect(Google.Identity.origin(serving: request.target.reference ?? "").value == "http://metadata.google.internal")
        #expect(try HTTP.Law.reads(.token(), with: Google.Identity.Metadata.router))
    }
}
