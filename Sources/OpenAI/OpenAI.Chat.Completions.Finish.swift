public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    public struct Finish: RawRepresentable, Sendable, Hashable {
        public var rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension OpenAI.Chat.Completions.Finish {
    public static let stop = Self(rawValue: "stop")

    public static let length = Self(rawValue: "length")

    public static let toolCalls = Self(rawValue: "tool_calls")

    public static let contentFilter = Self(rawValue: "content_filter")

    public static let functionCall = Self(rawValue: "function_call")
}

extension OpenAI.Chat.Completions.Finish {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        guard let text = json.string else { throw .mismatch("finish_reason") }
        self.init(rawValue: text)
    }

    public var json: IETF.RFC.`8259`.Value { .string(self.rawValue) }
}
