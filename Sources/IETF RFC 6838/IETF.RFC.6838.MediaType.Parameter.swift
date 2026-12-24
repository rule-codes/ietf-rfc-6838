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
        guard value.first == "\"" else {
            return value.isEmpty || !value.utf8.allSatisfy(isToken) ? nil : Swift::String(value)
        }
        guard value.count >= 2, value.last == "\"" else { return nil }
        var result = ""
        var escaped = false
        for character in value.dropFirst().dropLast() {
            if escaped {
                result.append(character)
                escaped = false
            } else if character == "\\" {
                escaped = true
            } else if character == "\"" {
                return nil
            } else {
                result.append(character)
            }
        }
        return escaped ? nil : result
    }

    var spelling: Swift::String {
        if !value.isEmpty, value.utf8.allSatisfy(Self.isToken) {
            return value
        }
        var result = "\""
        for character in value {
            if character == "\"" || character == "\\" {
                result.append("\\")
            }
            result.append(character)
        }
        result.append("\"")
        return result
    }
}

extension IETF.RFC.`6838`.MediaType.Parameter: CustomStringConvertible {

    public var description: Swift::String {
        "\(name)=\(spelling)"
    }
}
