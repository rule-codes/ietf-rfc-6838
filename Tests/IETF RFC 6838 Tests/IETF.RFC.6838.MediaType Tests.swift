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
}
