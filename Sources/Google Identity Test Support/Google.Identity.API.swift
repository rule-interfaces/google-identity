public import Google_Identity

extension Google.Identity.API {
    public static func served(_ api: Google.Identity.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
