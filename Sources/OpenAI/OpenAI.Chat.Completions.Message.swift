public import IETF_RFC_8259

extension OpenAI.Chat.Completions {
    public enum Message: Sendable, Hashable {
        case developer(Content)

        case system(Content)

        case user(Content)

        case assistant(Assistant)

        case tool(OpenAI.Chat.Completions.Tool.Result)
    }
}

extension OpenAI.Chat.Completions.Message {
    public var role: Role {
        switch self {
        case .developer: .developer

        case .system: .system

        case .user: .user

        case .assistant: .assistant

        case .tool: .tool
        }
    }
}

extension OpenAI.Chat.Completions.Message {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "message")
        switch try Role(json: fields.required("role")) {
        case .developer: self = .developer(try Content(json: fields.required("content")))

        case .system: self = .system(try Content(json: fields.required("content")))

        case .user: self = .user(try Content(json: fields.required("content")))

        case .assistant: self = .assistant(try Assistant(json: json))

        case .tool: self = .tool(try OpenAI.Chat.Completions.Tool.Result(json: json))
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .developer(let content), .system(let content), .user(let content):
            ["role": role.json, "content": content.json]

        case .assistant(let assistant): assistant.json

        case .tool(let result): result.json
        }
    }
}
