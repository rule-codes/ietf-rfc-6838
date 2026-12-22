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
}
