extension IETF.RFC.`6838`.MediaType.Name {

    public static let charset = Self(__unchecked: (), rawValue: "charset")
}

extension IETF.RFC.`6838`.MediaType {

    public var charset: Swift::String? {
        parameter(.charset)
    }

    public func with(charset: Swift::String) -> Self {
        var result = self
        result.parameters.removeAll { $0.name == .charset }
        result.parameters.append(Parameter(name: .charset, value: charset))
        return result
    }

    public var utf8: Self {
        with(charset: "utf-8")
    }
}
