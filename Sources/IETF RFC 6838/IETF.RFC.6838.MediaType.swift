extension IETF.RFC.`6838` {

    @frozen public struct MediaType: Sendable, Hashable {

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
        guard let solidus = text.utf8.firstIndex(of: UInt8(ascii: "/")) else {
            throw Error.missingSolidus(text)
        }
        let type: Name
        do throws(Name.Error) {
            type = try Name(text[..<solidus])
        } catch {
            throw Error.type(error)
        }
        let subtype: Name
        do throws(Name.Error) {
            subtype = try Name(text[text.utf8.index(after: solidus)...])
        } catch {
            throw Error.subtype(error)
        }
        self.init(type: type, subtype: subtype)
    }

    public var suffix: Name? {
        subtype.suffix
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
