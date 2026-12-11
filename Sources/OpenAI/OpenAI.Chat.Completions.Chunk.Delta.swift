public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Chunk {
    public struct Delta: Sendable, Hashable {
        public var role: OpenAI.Chat.Completions.Message.Role?

        public var content: String?

        public var toolCalls: [OpenAI.Chat.Completions.Tool.Call.Delta]?

        public init(
            role: OpenAI.Chat.Completions.Message.Role? = nil,
            content: String? = nil,
            toolCalls: [OpenAI.Chat.Completions.Tool.Call.Delta]? = nil
        ) {
            self.role = role
            self.content = content
            self.toolCalls = toolCalls
        }
    }
}

extension OpenAI.Chat.Completions.Chunk.Delta {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "delta")
        if let value = fields["role"] {
            self.role = try .init(json: value)
        } else {
            self.role = nil
        }
        self.content = try fields.string("content")
        if let array = try fields.array("tool_calls") {
            var deltas: [OpenAI.Chat.Completions.Tool.Call.Delta] = []
            for element in array { deltas.append(try .init(json: element)) }
            self.toolCalls = deltas
        } else {
            self.toolCalls = nil
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        if let role { fields.append(("role", role.json)) }
        if let content { fields.append(("content", .string(content))) }
        if let toolCalls { fields.append(("tool_calls", .array(.init(toolCalls.map(\.json))))) }
        return .object(.init(fields))
    }
}
