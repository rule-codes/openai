public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Message {
    public enum Content: Sendable, Hashable {
        case text(String)

        case parts([Part])
    }
}

extension OpenAI.Chat.Completions.Message.Content {
    public var text: String {
        switch self {
        case .text(let text): return text

        case .parts(let parts):
            var text = ""
            for case .text(let part) in parts { text += part }
            return text
        }
    }
}

extension OpenAI.Chat.Completions.Message.Content: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self = .text(value)
    }
}

extension OpenAI.Chat.Completions.Message.Content {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        switch json {
        case .string(let text): self = .text(text)

        case .array(let array):
            var parts: [Part] = []
            for element in array { parts.append(try Part(json: element)) }
            self = .parts(parts)

        default: throw .mismatch("content")
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .text(let text): .string(text)

        case .parts(let parts): .array(.init(parts.map(\.json)))
        }
    }
}
