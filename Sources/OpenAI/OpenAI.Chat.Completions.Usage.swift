public import Cardinal
public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    public struct Usage: Sendable, Hashable {
        public var prompt: Cardinal

        public var completion: Cardinal

        public var total: Cardinal

        public init(prompt: Cardinal, completion: Cardinal, total: Cardinal) {
            self.prompt = prompt
            self.completion = completion
            self.total = total
        }
    }
}

extension OpenAI.Chat.Completions.Usage {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "usage")
        self.prompt = try fields.the("prompt_tokens", fields.cardinal)
        self.completion = try fields.the("completion_tokens", fields.cardinal)
        self.total = try fields.the("total_tokens", fields.cardinal)
    }

    public var json: IETF.RFC.`8259`.Value {
        [
            "prompt_tokens": OpenAI.Decode.json(prompt),
            "completion_tokens": OpenAI.Decode.json(completion),
            "total_tokens": OpenAI.Decode.json(total),
        ]
    }
}
