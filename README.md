# ietf-rfc-6838

Use this package when you need a media type as RFC 6838 defines it: a type name, a subtype name and its parameters, such as text/plain or image/svg+xml.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6838", branch: "main")`
- `.product(name: "IETF RFC 6838", package: "ietf-rfc-6838")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6838` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6838

- `IETF.RFC.6838` (enum)
- `IETF.RFC.6838.MediaType` (struct)
- `IETF.RFC.6838.MediaType.Error` (enum)
- `IETF.RFC.6838.MediaType.Name` (struct)
- `IETF.RFC.6838.MediaType.Name.Error` (enum)
- `IETF.RFC.6838.MediaType.Parameter` (struct)
