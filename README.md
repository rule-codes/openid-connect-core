# openid-connect-core

An independent implementation of OpenID Connect Core. Not affiliated with, endorsed by or certified by the OpenID Foundation.

OpenID Connect Core 1.0: ID tokens and standard claims.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/openid-connect-core", branch: "main")`
- `.product(name: "OpenID Connect Core", package: "openid-connect-core")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `OpenID Connect Core` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### OpenID_Connect_Core

- `OpenID.Connect.Core` (enum)
- `OpenID.Connect.Core.Claims` (struct)
- `OpenID.Connect.Core.Claims.Email` (struct)
- `OpenID.Connect.Core.Claims.Name` (struct)
- `OpenID.Connect.Core.Error` (enum)
- `OpenID.Connect.Core.Subject` (struct)
