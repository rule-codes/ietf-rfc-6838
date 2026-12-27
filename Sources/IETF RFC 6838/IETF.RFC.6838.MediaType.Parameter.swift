internal import ASCII

extension IETF.RFC.`6838`.MediaType {

    @frozen public struct Parameter: Hashable {

        public let name: Name

        public let value: Swift::String

        public init(name: Name, value: Swift::String) {
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`6838`.MediaType.Parameter {

    static func isToken(_ unit: UInt8) -> Bool {
        switch unit {
        case UInt8(ascii: "!"), UInt8(ascii: "#"), UInt8(ascii: "$"), UInt8(ascii: "%"), UInt8(ascii: "&"),
            UInt8(ascii: "'"), UInt8(ascii: "*"), UInt8(ascii: "+"), UInt8(ascii: "-"), UInt8(ascii: "."),
            UInt8(ascii: "^"), UInt8(ascii: "_"), UInt8(ascii: "`"), UInt8(ascii: "|"), UInt8(ascii: "~"):
            return true

        default:
            return ASCII.Classification.isAlphanumeric(unit)
        }
    }

    static func unquoted(_ value: Substring) -> Swift::String? {
        let units = value.utf8
        guard units.first == UInt8(ascii: "\"") else {
            return value.isEmpty || !units.allSatisfy(isToken) ? nil : Swift::String(value)
        }
        guard units.count >= 2, units.last == UInt8(ascii: "\"") else { return nil }
        let content = units.dropFirst().dropLast()
        guard content.contains(where: isEscaped) else { return Swift::String(Substring(content)) }
        var result: [UInt8] = []
        result.reserveCapacity(content.count)
        var escaped = false
        for unit in content {
            if escaped {
                result.append(unit)
                escaped = false
            } else if unit == UInt8(ascii: "\\") {
                escaped = true
            } else if unit == UInt8(ascii: "\"") {
                return nil
            } else {
                result.append(unit)
            }
        }
        return escaped ? nil : Swift::String(decoding: result, as: UTF8.self)
    }

    private static func isEscaped(_ unit: UInt8) -> Bool {
        unit == UInt8(ascii: "\"") || unit == UInt8(ascii: "\\")
    }

    var spelling: Swift::String {
        let units = value.utf8
        if !value.isEmpty, units.allSatisfy(Self.isToken) {
            return value
        }
        guard units.contains(where: Self.isEscaped) else { return "\"\(value)\"" }
        var result: [UInt8] = []
        for unit in units {
            if Self.isEscaped(unit) { result.append(UInt8(ascii: "\\")) }
            result.append(unit)
        }
        return "\"\(Swift::String(decoding: result, as: UTF8.self))\""
    }
}

extension IETF.RFC.`6838`.MediaType.Parameter: CustomStringConvertible {

    public var description: Swift::String {
        "\(name)=\(spelling)"
    }
}
