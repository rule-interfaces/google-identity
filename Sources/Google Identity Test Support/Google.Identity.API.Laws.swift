public import Google_Identity

extension Google.Identity.API {
    @frozen
    public enum Laws {}
}

extension Google.Identity.API.Laws {
    public static func reads(_ call: Google.Identity.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: Google.Identity.API.router)
    }

    public static func answers<Head: HTTP.Answered>(
        _ operation: Head.Type,
        _ input: Head.Input,
        at path: Interface.Path<Google.Identity.API, Head.Owner>,
        as implementation: Google.Identity.API
    ) async -> Bool
    where Head.Input: Copyable, Head.Output: Equatable & Copyable, Head.Failure: Equatable {
        await HTTP.Law.answers(operation, input, at: path, as: implementation)
    }
}
