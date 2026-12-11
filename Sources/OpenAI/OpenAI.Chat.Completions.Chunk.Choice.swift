public import IETF_RFC_8259
public import Ordinal

extension OpenAI.Chat.Completions.Chunk {
    public struct Choice: Sendable, Hashable {
        public var index: Ordinal

        public var delta: Delta

        public var finishReason: OpenAI.Chat.Completions.Finish?

        public init(index: Ordinal, delta: Delta, finishReason: OpenAI.Chat.Completions.Finish? = nil) {
            self.index = index
            self.delta = delta
            self.finishReason = finishReason
        }
    }
}

extension OpenAI.Chat.Completions.Chunk.Choice {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "choices")
        self.index = try fields.the("index", fields.ordinal)
        self.delta = try .init(json: fields.required("delta"))
        if let value = fields["finish_reason"] {
            self.finishReason = try .init(json: value)
        } else {
            self.finishReason = nil
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        [
            "index": OpenAI.Decode.json(index),
            "delta": delta.json,
            "finish_reason": finishReason?.json ?? .null,
        ]
    }
}
