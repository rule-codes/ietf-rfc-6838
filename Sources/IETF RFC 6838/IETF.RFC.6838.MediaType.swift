extension IETF.RFC.`6838` {

    @frozen public struct MediaType: Hashable {

        public let type: Name

        public let subtype: Name

        public var parameters: [Parameter]

        public init(type: Name, subtype: Name, parameters: [Parameter] = []) {
            self.type = type
            self.subtype = subtype
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`6838`.MediaType {

    public init(_ string: some StringProtocol) throws(Error) {
        let text = Swift::String(string)
        var rest: Substring? = Substring(text)
        let essence = Self.trimmed(Self.part(of: &rest) ?? Substring(text))
        guard let solidus = essence.utf8.firstIndex(of: UInt8(ascii: "/")) else {
            throw Error.missingSolidus(text)
        }
        let type: Name
        do throws(Name.Error) {
            type = try Name(essence[..<solidus])
        } catch {
            throw Error.type(error)
        }
        let subtype: Name
        do throws(Name.Error) {
            subtype = try Name(essence[essence.utf8.index(after: solidus)...])
        } catch {
            throw Error.subtype(error)
        }
        var parameters: [Parameter] = []
        while let part = Self.part(of: &rest) {
            let parameter = Self.trimmed(part)
            guard let equals = parameter.utf8.firstIndex(of: UInt8(ascii: "=")),
                let value = Parameter.unquoted(parameter[parameter.utf8.index(after: equals)...])
            else {
                throw Error.parameter(Swift::String(parameter))
            }
            do throws(Name.Error) {
                parameters.append(Parameter(name: try Name(parameter[..<equals]), value: value))
            } catch {
                throw Error.parameter(Swift::String(parameter))
            }
        }
        self.init(type: type, subtype: subtype, parameters: parameters)
    }

    public var suffix: Name? {
        subtype.suffix
    }

    public func parameter(_ name: Name) -> Swift::String? {
        parameters.first { $0.name == name }?.value
    }

    static func trimmed(_ text: Substring) -> Substring {
        guard let first = text.firstIndex(where: { $0 != " " && $0 != "\t" }),
            let last = text.lastIndex(where: { $0 != " " && $0 != "\t" })
        else {
            return text[text.endIndex...]
        }
        return text[first...last]
    }

    static func part(of rest: inout Substring?) -> Substring? {
        while let text = rest {
            var end: Substring.Index?
            var quoted = false
            var escaped = false
            for index in text.indices {
                let character = text[index]
                if escaped {
                    escaped = false
                } else if quoted, character == "\\" {
                    escaped = true
                } else if character == "\"" {
                    quoted.toggle()
                } else if character == ";", !quoted {
                    end = index
                    break
                }
            }
            let part = text[..<(end ?? text.endIndex)]
            rest = end.map { text[text.index(after: $0)...] }
            if !Self.trimmed(part).isEmpty {
                return part
            }
        }
        return nil
    }
}

extension IETF.RFC.`6838`.MediaType: CustomStringConvertible {

    public var description: Swift::String {
        var result = "\(type)/\(subtype)"
        for parameter in parameters {
            result += "; \(parameter)"
        }
        return result
    }
}

#if !hasFeature(Embedded)
    extension IETF.RFC.`6838`.MediaType: Codable {

        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let text = try container.decode(Swift::String.self)
            do throws(Error) {
                self = try Self(text)
            } catch {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: error.description)
            }
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif
