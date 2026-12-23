#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC
    import IETF_RFC_6838
    import Testing

    extension Allocations {
        @Test
        func `IETF RFC 6838 MediaType with a charset makes at most one allocation`() {
            let mediaType = IETF.RFC.`6838`.MediaType(type: .text, subtype: .text)
            Self.record("IETF.RFC.`6838`.MediaType.with(charset:)", expected: 1) { Benchmark.consume(mediaType.with(charset: "utf-8")) }
        }

        @Test
        func `IETF RFC 6838 MediaType utf8 makes at most one allocation`() {
            let mediaType = IETF.RFC.`6838`.MediaType(type: .text, subtype: .text)
            Self.record("IETF.RFC.`6838`.MediaType.utf8", expected: 1) { Benchmark.consume(mediaType.utf8) }
        }
    }
#endif
