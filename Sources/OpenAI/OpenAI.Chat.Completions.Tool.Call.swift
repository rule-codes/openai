public import IETF_RFC_8259
import Ordinal

extension OpenAI.Chat.Completions.Tool {
    public struct Call: Sendable, Hashable {
        public var id: String

        public var name: String

        public var arguments: String

        public init(id: String, name: String, arguments: String) {
            self.id = id
            self.name = name
            self.arguments = arguments
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Call {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "tool_calls")
        guard try fields.the("type", fields.string) == "function" else { throw .mismatch("type") }
        let function = try OpenAI.Decode.Fields(fields.required("function"), "function")
        self.id = try fields.the("id", fields.string)
        self.name = try function.the("name", function.string)
        self.arguments = try function.the("arguments", function.string)
    }

    public var json: IETF.RFC.`8259`.Value {
        [
            "id": .string(id),
            "type": "function",
            "function": ["name": .string(name), "arguments": .string(arguments)],
        ]
    }
}

extension OpenAI.Chat.Completions.Tool.Call {
    public static func join(_ deltas: some Swift.Sequence<Delta>) throws(OpenAI.Decode.Error) -> [Self] {
        var parts: [Ordinal: (id: String?, name: String?, arguments: String)] = [:]
        for delta in deltas {
            var part = parts[delta.index] ?? (nil, nil, "")
            if part.id == nil { part.id = delta.id }
            if let name = delta.name { part.name = (part.name ?? "") + name }
            if let arguments = delta.arguments { part.arguments += arguments }
            parts[delta.index] = part
        }
        var calls: [Self] = []
        for index in parts.keys.sorted() {
            guard let part = parts[index] else { continue }
            guard let id = part.id else { throw .missing("id") }
            guard let name = part.name else { throw .missing("name") }
            calls.append(Self(id: id, name: name, arguments: part.arguments))
        }
        return calls
    }
}
