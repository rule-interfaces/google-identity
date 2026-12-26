public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Google.Identity.Metadata.Token: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "computeMetadata/v1/instance/service-accounts/default/token"
        HTTP.Header.Exact<HTTP.Router.Request>(.init(unchecked: "Metadata-Flavor"), .init(unchecked: "Google"))
    }
}
