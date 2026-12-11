public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Stream {
    public struct Options: Sendable, Hashable {
        public var includeUsage: Bool?

        public init(includeUsage: Bool? = nil) {
            self.includeUsage = includeUsage
        }
    }
}

extension OpenAI.Chat.Completions.Stream.Options {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "stream_options")
        self.includeUsage = try fields.bool("include_usage")
    }

    public var json: IETF.RFC.`8259`.Value {
        guard let includeUsage else { return .object(.init()) }
        return ["include_usage": .bool(includeUsage)]
    }
}
