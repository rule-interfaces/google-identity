# google-identity

An unofficial interface for the Google API. Not affiliated with or endorsed by Google.

Google Identity's OAuth 2.0 and OpenID Connect: consent, tokens and the signed-in user's claims, as one typed interface.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-interfaces/google-identity", branch: "main")`
- `.product(name: "Google Identity", package: "google-identity")`
- `.product(name: "Google Identity HTTP Client", package: "google-identity")`, which needs `traits: ["HTTPClient"]` on the `.package` line
- `.product(name: "Google Identity Service", package: "google-identity")`, which needs `traits: ["Service"]` on the `.package` line
- `.product(name: "Google Identity Test Support", package: "google-identity")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Google Identity` (library)
- `Google Identity HTTP Client` (library)
- `Google Identity Service` (library)
- `Google Identity Test Support` (library)

## Traits

- `HTTPClient`
- `Service`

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
- `Google.Identity.Metadata` (struct)
- `Google.Identity.Metadata.Interface` (protocol)
- `Google.Identity.Token` (struct)
- `Google.Identity.Token.Grant` (struct)
- `Google.Identity.Token.Grant.Kind` (enum)
- `Google.Identity.Tokens` (struct)
- `Google.Identity.Tokens.Interface` (protocol)
- `Google.Identity.Users` (struct)
- `Google.Identity.Users.Interface` (protocol)

### Google_Identity_Service

- `Google.Identity.Service` (enum)
- `Google.Identity.Service.Account` (struct)
- `Google.Identity.Service.Account.Error` (enum)
- `Google.Identity.Service.Session` (class)

### Google_Identity_Test_Support

- `Google.Identity.API.Laws` (enum)

## Operations

### `Google.Identity.Metadata`

- `token()`: `GET /computeMetadata/v1/instance/service-accounts/default/token`

### `Google.Identity.Tokens`

- `create(_:)`: `POST /token`

### `Google.Identity.Users`

- `me(access:)`: `GET`, route not read

## Laws

- `Google.Identity.API.Laws.answers(_:_:at:as:)`
- `Google.Identity.API.Laws.reads(_:)`
