public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_Reply
import IETF_RFC_9110

extension Google.Identity.Users.Me: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "v1/userinfo"
        HTTP.Bearer()
    }

    public static var reply: HTTP.Reply.Answer<Google.Identity.Claims, Google.Identity.Failure.Refusal> {
        .init(Google.Identity.Claims(), or: Google.Identity.Failure.refusal)
    }
}
