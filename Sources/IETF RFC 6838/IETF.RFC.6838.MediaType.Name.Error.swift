extension IETF.RFC.`6838`.MediaType.Name {

    public enum Error: Swift::Error, Equatable {

        case empty

        case tooLong(Int)

        case invalidFirst(UInt8)

        case invalidCharacter(UInt8)
    }
}

extension IETF.RFC.`6838`.MediaType.Name.Error: CustomStringConvertible {

    public var description: Swift::String {
        switch self {
        case .empty:
            return "A name has at least one character"

        case .tooLong(let count):
            return "A name has at most 127 characters, not \(count)"

        case .invalidFirst(let unit):
            return "A name starts with a letter or a digit, not byte \(unit)"

        case .invalidCharacter(let unit):
            return "A name holds only letters, digits and !#$&-^_.+, not byte \(unit)"
        }
    }
}

extension IETF.RFC.`6838`.MediaType.Name.Error: Swift.Hashable {}
