public import HTTP
import HTTP_Router
import HTTP_Router_Form
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Google.Identity.Tokens.Create: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        HTTP.Segment("token")
        HTTP.Body.form(Google.Identity.Token.Grant.self)
    }
}
