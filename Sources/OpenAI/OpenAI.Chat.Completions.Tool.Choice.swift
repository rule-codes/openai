public import IETF_RFC_8259

extension OpenAI.Chat.Completions.Tool {
    public enum Choice: Sendable, Hashable {
        case none

        case auto

        case required

        case function(String)
    }
}

extension OpenAI.Chat.Completions.Tool.Choice {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        switch json {
        case .string("none"): self = .none

        case .string("auto"): self = .auto

        case .string("required"): self = .required

        case .object:
            let fields = try OpenAI.Decode.Fields(json, "tool_choice")
            guard try fields.the("type", fields.string) == "function" else { throw .mismatch("type") }
            let function = try OpenAI.Decode.Fields(fields.required("function"), "function")
            self = .function(try function.the("name", function.string))

        default: throw .mismatch("tool_choice")
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        switch self {
        case .none: "none"

        case .auto: "auto"

        case .required: "required"

        case .function(let name): ["type": "function", "function": ["name": .string(name)]]
        }
    }
}
