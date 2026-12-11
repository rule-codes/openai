public import IETF_RFC_8259

extension OpenAI {
    public protocol Document: Sendable {
        init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error)

        var json: IETF.RFC.`8259`.Value { get }
    }
}

extension OpenAI.Chat.Completions.Request: OpenAI.Document {}

extension OpenAI.Chat.Completions.Completion: OpenAI.Document {}

extension OpenAI.Chat.Completions.Chunk: OpenAI.Document {}

extension OpenAI.Error: OpenAI.Document {}
