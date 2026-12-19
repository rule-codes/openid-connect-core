# openid-connect-core

Use this package when a relying party reads who signed in from an OpenID Connect provider: the subject identifier and the standard claims of OpenID Connect Core 1.0, section 5.1, as a UserInfo response or ID token payload carries them.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/openid-connect-core", branch: "main")`
- `.product(name: "OpenID Connect Core", package: "openid-connect-core")`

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
- `OpenID.Connect.Core.Error` (enum)
- `OpenID.Connect.Core.Subject` (struct)

## Laws

- `sub` is required, case-sensitive, and at most 255 ASCII characters (sections 2 and 5.3.2).
- `email` is an RFC 5322 address; `email_verified` is a JSON boolean (section 5.1). The text "true" is not a boolean: a provider that sends it is read by that provider's interface, not here.
- `email.confirmed` is the address only when `email_verified` is true.
- `picture` is a URL and `locale` a BCP 47 language tag (section 5.1).
