import Foundation
import IETF_RFC_6838
import Testing

@Suite struct `IETF.RFC.6838.MediaType Tests` {

    typealias MediaType = IETF.RFC.`6838`.MediaType

    @Test func `A type and a subtype read from type/subtype, folded to lower case`() throws {
        let mediaType = try MediaType("Text/Plain")
        #expect(mediaType.type == .text)
        #expect(mediaType.subtype.rawValue == "plain")
        #expect(mediaType.description == "text/plain")
    }

    @Test func `Text without a solidus is no media type`() {
        #expect(throws: MediaType.Error.missingSolidus("text")) { try MediaType("text") }
    }

    @Test func `Empty text is no media type`() {
        #expect(throws: MediaType.Error.missingSolidus("")) { try MediaType("") }
    }

    @Test func `An empty subtype is refused`() {
        #expect(throws: MediaType.Error.subtype(.empty)) { try MediaType("text/") }
    }

    @Test func `A name starts with a letter or a digit`() {
        #expect(throws: MediaType.Name.Error.invalidFirst(UInt8(ascii: "+"))) { try MediaType.Name("+json") }
    }

    @Test func `A name holds no space`() {
        #expect(throws: MediaType.Name.Error.invalidCharacter(UInt8(ascii: " "))) { try MediaType.Name("a b") }
    }

    @Test func `A name has at most 127 characters`() throws {
        _ = try MediaType.Name(Swift::String(repeating: "a", count: 127))
        #expect(throws: MediaType.Name.Error.tooLong(128)) {
            try MediaType.Name(Swift::String(repeating: "a", count: 128))
        }
    }

    @Test func `A structured syntax suffix follows the last plus`() throws {
        #expect(try MediaType("image/svg+xml").suffix?.rawValue == "xml")
        #expect(try MediaType("text/plain").suffix == nil)
    }

    @Test func `Parameters are written after the essence`() throws {
        var mediaType = try MediaType("text/plain")
        mediaType.parameters = [.init(name: try .init("charset"), value: "utf-8")]
        #expect(mediaType.description == "text/plain; charset=utf-8")
    }

    @Test func `Parameters are read after the essence, a quoted value unquoted`() throws {
        let mediaType = try MediaType("multipart/form-data; Boundary=\"a b\"; charset=utf-8")
        #expect(mediaType.type == .multipart)
        #expect(mediaType.parameter(try .init("boundary")) == "a b")
        #expect(mediaType.parameter(try .init("charset")) == "utf-8")
        #expect(mediaType.description == "multipart/form-data; boundary=\"a b\"; charset=utf-8")
    }

    @Test func `utf8 states charset utf-8`() throws {
        let mediaType = try MediaType("text/plain").utf8
        #expect(mediaType.description == "text/plain; charset=utf-8")
        #expect(mediaType.charset == "utf-8")
    }

    @Test func `with charset replaces a charset and keeps other parameters`() throws {
        let mediaType = try MediaType("text/plain; Charset=latin1; format=flowed")
        #expect(mediaType.with(charset: "utf-8").description == "text/plain; format=flowed; charset=utf-8")
    }

    @Test func `A parameter without a value is refused`() {
        #expect(throws: MediaType.Error.parameter("charset")) { try MediaType("text/plain; charset") }
    }

    @Test func `A media type is coded as its text`() throws {
        let mediaType = try MediaType("text/html; charset=utf-8")
        let data = try JSONEncoder().encode(mediaType)
        #expect(try JSONDecoder().decode(MediaType.self, from: data) == mediaType)
    }

    @Test func `An empty or malformed type name is refused as the type`() {
        #expect(throws: MediaType.Error.type(.empty)) { try MediaType("/plain") }
        #expect(throws: MediaType.Error.type(.invalidCharacter(UInt8(ascii: " ")))) { try MediaType("te xt/plain") }
    }

    @Test func `Nothing after the last plus is no suffix`() throws {
        #expect(try MediaType("image/svg+").suffix == nil)
    }

    @Test func `Spaces and tabs around the parts, and parts of nothing else, are left out`() throws {
        let mediaType = try MediaType(" \ttext/plain\t ; ;\t; charset=utf-8 \t;")
        #expect(mediaType.description == "text/plain; charset=utf-8")
    }

    @Test func `A semicolon in a quoted value ends no parameter, and one after it does`() throws {
        let mediaType = try MediaType(#"text/plain; a="x;y"; b="p\";q"; c=z"#)
        #expect(mediaType.parameters.map(\.name.rawValue) == ["a", "b", "c"])
        #expect(mediaType.parameters.map(\.value) == ["x;y", #"p";q"#, "z"])
    }

    @Test func `A backslash in a quoted value stands before the character it keeps, and is written back so`() throws {
        let mediaType = try MediaType(#"text/plain; a="say \"b\\c\" \now""#)
        #expect(mediaType.parameters.map(\.value) == [#"say "b\c" now"#])
        #expect(mediaType.description == #"text/plain; a="say \"b\\c\" now""#)
    }

    @Test func `An empty value is written as an empty quoted string, and read back`() throws {
        let mediaType = try MediaType(#"text/plain; a="""#)
        #expect(mediaType.parameters.map(\.value) == [""])
        #expect(mediaType.description == #"text/plain; a="""#)
    }

    @Test func `A value that starts with a combining mark is read back as it was written`() throws {
        let value = "\u{301};\"\u{301}"
        let written = MediaType(type: .text, subtype: .text, parameters: [.init(name: .charset, value: value)]).description
        #expect(try MediaType(written).charset == value)
    }

    @Test(arguments: ["a=", "a=b c", "a=é", #"a=""#, #"a="b"#, #"a="b"c""#, #"a="b\""#, "=b", "é=b"])
    func `A parameter with a malformed name or value is refused with its text`(text: Swift::String) {
        #expect(throws: MediaType.Error.parameter(text)) { try MediaType("text/plain; \(text)") }
    }

    @Test func `An error says what is wrong and with which part`() {
        #expect(MediaType.Error.missingSolidus("text").description == #"A media type is written as type/subtype; "text" has no "/""#)
        #expect(MediaType.Error.type(.empty).description == "Type name: A name has at least one character")
        #expect(MediaType.Error.subtype(.tooLong(128)).description == "Subtype name: A name has at most 127 characters, not 128")
        #expect(
            MediaType.Error.parameter("a=").description
                == #"A parameter is written as name=value, with a token or a quoted string as value; "a=" is not"#
        )
    }

    @Test func `Coded text that is no media type is refused with the reason`() throws {
        let error = #expect(throws: DecodingError.self) { try JSONDecoder().decode([MediaType].self, from: Data(#"["text"]"#.utf8)) }
        guard case .dataCorrupted(let context) = try #require(error) else {
            Issue.record("\(error as Any)")
            return
        }
        #expect(context.debugDescription == MediaType.Error.missingSolidus("text").description)
    }
}
