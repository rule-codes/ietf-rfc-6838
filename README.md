# ietf-rfc-6838

Use this package when you need a media type as RFC 6838 defines it: a type name, a subtype name and its parameters, such as `text/plain` or `image/svg+xml`.

Class: standard.

RFC 6838 is the document that defines what a media type is and how its names are formed. The MIME Content-Type field of RFC 2045 and the HTTP media-type of RFC 9110 carry one; they build on this package.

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
- `IETF.RFC.6838.MediaType` (struct): `type`, `subtype`, `parameters`, `suffix`, `charset`, `with(charset:)`, `utf8`; `init(_:)` reads `type/subtype`. `utf8` and `with(charset:)` set the `charset` parameter last and replace any earlier one.
- `IETF.RFC.6838.MediaType.Name` (struct): a restricted-name of section 4.2, at most 127 characters, folded to lower case; the top-level type names `text`, `image`, `audio`, `video`, `application`, `multipart` and `message`.
- `IETF.RFC.6838.MediaType.Parameter` (struct): a parameter name and its value.
- `IETF.RFC.6838.MediaType.Error`, `IETF.RFC.6838.MediaType.Name.Error` (enums)
