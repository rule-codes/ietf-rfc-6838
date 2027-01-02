#if Coder
    import Coder
    import IETF_RFC_6838
    import Testing

    @Suite struct `IETF.RFC.6838.MediaType+Coder.Textual Tests` {

        @Test func `a media type is coded as its text`() throws {
            #expect(try IETF.RFC.`6838`.MediaType(coded: "text/html").coded == "text/html")
        }

        @Test func `a text that is no media type is refused with the reason`() throws {
            let text = "texthtml"
            let reason = try #require(throws: IETF.RFC.`6838`.MediaType.Error.self) { try IETF.RFC.`6838`.MediaType(text) }
            #expect(throws: Coder::Coder.Refusal(expected: "RFC 6838 media type", text: text, reason: reason)) { try IETF.RFC.`6838`.MediaType(coded: text) }
        }
    }
#endif
