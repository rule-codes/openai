public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Message {
    public struct Assistant: Sendable, Hashable {
        public var content: String?

        public var toolCalls: [OpenAI.Chat.Completions.Tool.Call]?

        public init(content: String? = nil, toolCalls: [OpenAI.Chat.Completions.Tool.Call]? = nil) {
            self.content = content
            self.toolCalls = toolCalls
        }
    }
}

extension OpenAI.Chat.Completions.Message.Assistant {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "message")
        guard try fields.the("role", fields.string) == "assistant" else { throw .mismatch("role") }
        self.content = try fields.string("content")
        if let array = try fields.array("tool_calls") {
            var calls: [OpenAI.Chat.Completions.Tool.Call] = []
            for element in array { calls.append(try .init(json: element)) }
            self.toolCalls = calls
        } else {
            self.toolCalls = nil
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            ("role", "assistant"),
            ("content", content.map { .string($0) } ?? .null),
        ]
        if let toolCalls { fields.append(("tool_calls", .array(.init(toolCalls.map(\.json))))) }
        return .object(.init(fields))
    }
}
