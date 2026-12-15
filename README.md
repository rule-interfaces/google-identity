# google-identity

Log people in with Google over an HTTP client: the consent address, the token exchange, and the signed-in user's OpenID Connect claims from Google's userinfo endpoint.

Class: composition.

## Install

- `.package(url: "https://github.com/rule-interfaces/google-identity", branch: "main")`
- `.product(name: "Google Identity", package: "google-identity")`
- `.product(name: "Google Identity HTTP Client", package: "google-identity")`
- `.product(name: "Google Identity Test Support", package: "google-identity")`

## Products

- `Google Identity` (library)
- `Google Identity HTTP Client` (library)
- `Google Identity Test Support` (library)

## Traits

- `HTTPClient`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Google_Identity

- `Google.Identity` (enum)
- `Google.Identity.API` (struct)
- `Google.Identity.API.Interface` (protocol)
- `Google.Identity.Claims` (struct)
- `Google.Identity.Claims.Body` (typealias)
- `Google.Identity.Claims.Buffer` (typealias)
- `Google.Identity.Claims.Failure` (typealias)
- `Google.Identity.Claims.Input` (typealias)
- `Google.Identity.Claims.Output` (typealias)
- `Google.Identity.Consent` (struct)
- `Google.Identity.Consent.Access` (enum)
- `Google.Identity.Consent.Prompt` (enum)
- `Google.Identity.Credential` (struct)
- `Google.Identity.Error` (struct)
- `Google.Identity.Failure` (enum)
- `Google.Identity.Failure.Refusal` (struct)
- `Google.Identity.Failure.Refusal.Body` (typealias)
- `Google.Identity.Failure.Refusal.Buffer` (typealias)
- `Google.Identity.Failure.Refusal.Failure` (typealias)
- `Google.Identity.Failure.Refusal.Input` (typealias)
- `Google.Identity.Failure.Refusal.Output` (typealias)
- `Google.Identity.Token` (struct)
- `Google.Identity.Token.Grant` (struct)
- `Google.Identity.Token.Grant.Kind` (enum)
- `Google.Identity.Tokens` (struct)
- `Google.Identity.Tokens.Interface` (protocol)
- `Google.Identity.Users` (struct)
- `Google.Identity.Users.Interface` (protocol)

### Google_Identity_Test_Support

- `Google.Identity.API.Call` (typealias)
- `Google.Identity.API.Coproduct` (enum)
- `Google.Identity.API.Coproduct.Cases` (struct)
- `Google.Identity.API.Coproduct.Eliminator` (struct)
- `Google.Identity.API.Coproduct.Embedding` (typealias)
- `Google.Identity.API.Coproduct.Folds` (struct)
- `Google.Identity.API.Coproduct.Owner` (typealias)
- `Google.Identity.API.Coproduct.Prisms` (struct)
- `Google.Identity.API.Embedding` (struct)
- `Google.Identity.API.Model` (protocol)
- `Google.Identity.API.Structure` (enum)
- `Google.Identity.API.Structure.Members` (typealias)
- `Google.Identity.API.Structure.Operations` (typealias)
- `Google.Identity.API.Structure.Owner` (typealias)
- `Google.Identity.API.Structure.tokens` (enum)
- `Google.Identity.API.Structure.tokens.Owner` (typealias)
- `Google.Identity.API.Structure.tokens.Value` (typealias)
- `Google.Identity.API.Structure.users` (enum)
- `Google.Identity.API.Structure.users.Owner` (typealias)
- `Google.Identity.API.Structure.users.Value` (typealias)
- `Google.Identity.Consent.Fields` (struct)
- `Google.Identity.Token.Coder` (struct)
- `Google.Identity.Token.Grant.Fields` (struct)
- `Google.Identity.Tokens.Call` (typealias)
- `Google.Identity.Tokens.Coproduct` (enum)
- `Google.Identity.Tokens.Coproduct.Cases` (struct)
- `Google.Identity.Tokens.Coproduct.Eliminator` (struct)
- `Google.Identity.Tokens.Coproduct.Embedding` (typealias)
- `Google.Identity.Tokens.Coproduct.Folds` (struct)
- `Google.Identity.Tokens.Coproduct.Owner` (typealias)
- `Google.Identity.Tokens.Coproduct.Prisms` (struct)
- `Google.Identity.Tokens.Create` (enum)
- `Google.Identity.Tokens.Create.Application` (typealias)
- `Google.Identity.Tokens.Create.Call` (typealias)
- `Google.Identity.Tokens.Create.Failure` (typealias)
- `Google.Identity.Tokens.Create.Function` (typealias)
- `Google.Identity.Tokens.Create.Input` (struct)
- `Google.Identity.Tokens.Create.Input.Parameters` (typealias)
- `Google.Identity.Tokens.Create.Output` (typealias)
- `Google.Identity.Tokens.Create.Owner` (typealias)
- `Google.Identity.Tokens.Create.Returned` (typealias)
- `Google.Identity.Tokens.Embedding` (struct)
- `Google.Identity.Tokens.Embedding.Create` (struct)
- `Google.Identity.Tokens.Model` (protocol)
- `Google.Identity.Tokens.Structure` (enum)
- `Google.Identity.Tokens.Structure.Members` (typealias)
- `Google.Identity.Tokens.Structure.Operations` (typealias)
- `Google.Identity.Tokens.Structure.Owner` (typealias)
- `Google.Identity.Users.Call` (typealias)
- `Google.Identity.Users.Coproduct` (enum)
- `Google.Identity.Users.Coproduct.Cases` (struct)
- `Google.Identity.Users.Coproduct.Eliminator` (struct)
- `Google.Identity.Users.Coproduct.Embedding` (typealias)
- `Google.Identity.Users.Coproduct.Folds` (struct)
- `Google.Identity.Users.Coproduct.Owner` (typealias)
- `Google.Identity.Users.Coproduct.Prisms` (struct)
- `Google.Identity.Users.Embedding` (struct)
- `Google.Identity.Users.Embedding.Me` (struct)
- `Google.Identity.Users.Me` (enum)
- `Google.Identity.Users.Me.Application` (typealias)
- `Google.Identity.Users.Me.Call` (typealias)
- `Google.Identity.Users.Me.Failure` (typealias)
- `Google.Identity.Users.Me.Function` (typealias)
- `Google.Identity.Users.Me.Input` (struct)
- `Google.Identity.Users.Me.Input.Parameters` (typealias)
- `Google.Identity.Users.Me.Output` (typealias)
- `Google.Identity.Users.Me.Owner` (typealias)
- `Google.Identity.Users.Me.Returned` (typealias)
- `Google.Identity.Users.Model` (protocol)
- `Google.Identity.Users.Structure` (enum)
- `Google.Identity.Users.Structure.Members` (typealias)
- `Google.Identity.Users.Structure.Operations` (typealias)
- `Google.Identity.Users.Structure.Owner` (typealias)

## Operations

### `Google.Identity.Tokens`

- `create(_:)`: `POST /token`

### `Google.Identity.Users`

- `me(access:)`: `GET /`

## Laws

- `Google.Identity.API.Laws.answers(_:_:at:as:)`
- `Google.Identity.API.Laws.reads(_:)`
- `Google.Identity.API.address(of:)` resolves `/token` against `https://oauth2.googleapis.com` and every other path against `https://openidconnect.googleapis.com`.
- `Google.Identity.Consent(credential, redirect:, state:)` is `https://accounts.google.com/o/oauth2/v2/auth` with the client id, the redirect, `response_type=code`, the scope (by default `openid email profile`), the access type, the prompt and the state, as a form.
- `users.me` answers with the user's OpenID Connect Core claims. Google sometimes writes `email_verified` as the text `"true"` or `"false"`; it is read as the boolean it means. Every other claim follows `openid-connect-core`.
- A response with a status from 400 to 599 is `Google.Identity.Failure.refused` with the status and Google's words, read from OAuth's `{"error", "error_description"}` or the API's `{"error": {"message", "errors": [{"reason"}]}}`.
