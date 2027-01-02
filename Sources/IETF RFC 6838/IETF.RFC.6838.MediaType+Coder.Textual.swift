#if Coder
    public import Coder

    extension IETF.RFC.`6838`.MediaType: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            do throws(IETF.RFC.`6838`.MediaType.Error) {
                try self.init(text)
            } catch {
                throw Coder::Coder.Refusal(expected: "RFC 6838 media type", text: text, reason: error)
            }
        }

        public var coded: Swift::String { description }
    }
#endif
