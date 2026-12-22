extension IETF.RFC.`6838`.MediaType {

    public enum Error: Swift::Error, Equatable {

        case missingSolidus(Swift::String)

        case type(Name.Error)

        case subtype(Name.Error)

        case parameter(Swift::String)
    }
}

extension IETF.RFC.`6838`.MediaType.Error: CustomStringConvertible {

    public var description: Swift::String {
        switch self {
        case .missingSolidus(let text):
            return "A media type is written as type/subtype; \"\(text)\" has no \"/\""

        case .type(let error):
            return "Type name: \(error)"

        case .subtype(let error):
            return "Subtype name: \(error)"

        case .parameter(let text):
            return "A parameter is written as name=value, with a token or a quoted string as value; \"\(text)\" is not"
        }
    }
}

extension IETF.RFC.`6838`.MediaType.Error: Swift.Hashable {}
