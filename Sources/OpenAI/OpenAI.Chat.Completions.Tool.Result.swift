public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Tool {
    public struct Result: Sendable, Hashable {
        public var id: String

        public var content: OpenAI.Chat.Completions.Message.Content

        public init(id: String, content: OpenAI.Chat.Completions.Message.Content) {
            self.id = id
            self.content = content
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Result {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "message")
        guard try fields.the("role", fields.string) == "tool" else { throw .mismatch("role") }
        self.content = try .init(json: fields.required("content"))
        self.id = try fields.the("tool_call_id", fields.string)
    }

    public var json: IETF.RFC.`8259`.Value {
        ["role": "tool", "content": content.json, "tool_call_id": .string(id)]
    }
}
