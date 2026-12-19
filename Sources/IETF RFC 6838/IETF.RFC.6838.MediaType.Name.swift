extension IETF.RFC.`6838`.MediaType {

    @frozen public struct Name: Sendable, Hashable {

        public let rawValue: Swift::String

        public init(__unchecked: Void, rawValue: Swift::String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6838`.MediaType.Name {

    public static let limit = 127

    public init(_ string: some StringProtocol) throws(Error) {
        let units = string.utf8
        guard let first = units.first else {
            throw Error.empty
        }
        guard units.count <= Self.limit else {
            throw Error.tooLong(units.count)
        }
        guard Self.isAlphanumeric(first) else {
            throw Error.invalidFirst(first)
        }
        for unit in units.dropFirst() where !Self.isRestricted(unit) {
            throw Error.invalidCharacter(unit)
        }
        self.init(__unchecked: (), rawValue: Swift::String(string).lowercased())
    }

    static func isAlphanumeric(_ unit: UInt8) -> Bool {
        (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(unit)
            || (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(unit)
            || (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(unit)
    }

    static func isRestricted(_ unit: UInt8) -> Bool {
        switch unit {
        case UInt8(ascii: "!"), UInt8(ascii: "#"), UInt8(ascii: "$"), UInt8(ascii: "&"), UInt8(ascii: "-"),
            UInt8(ascii: "^"), UInt8(ascii: "_"), UInt8(ascii: "."), UInt8(ascii: "+"):
            return true

        default:
            return isAlphanumeric(unit)
        }
    }

    public var suffix: Self? {
        let spelling: Swift::String = self.rawValue
        guard let plus = spelling.utf8.lastIndex(of: UInt8(ascii: "+")) else { return nil }
        let rest = spelling[spelling.utf8.index(after: plus)...]
        return rest.isEmpty ? nil : Self(__unchecked: (), rawValue: Swift::String(rest))
    }
}

extension IETF.RFC.`6838`.MediaType.Name: CustomStringConvertible {

    public var description: Swift::String {
        rawValue
    }
}

extension IETF.RFC.`6838`.MediaType.Name {

    public static let text = Self(__unchecked: (), rawValue: "text")

    public static let image = Self(__unchecked: (), rawValue: "image")

    public static let audio = Self(__unchecked: (), rawValue: "audio")

    public static let video = Self(__unchecked: (), rawValue: "video")

    public static let application = Self(__unchecked: (), rawValue: "application")

    public static let multipart = Self(__unchecked: (), rawValue: "multipart")

    public static let message = Self(__unchecked: (), rawValue: "message")
}
