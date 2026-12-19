extension IETF.RFC.`6838`.MediaType {

    @frozen public struct Parameter: Sendable, Hashable {

        public let name: Name

        public let value: Swift::String

        public init(name: Name, value: Swift::String) {
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`6838`.MediaType.Parameter: CustomStringConvertible {

    public var description: Swift::String {
        "\(name)=\(value)"
    }
}
