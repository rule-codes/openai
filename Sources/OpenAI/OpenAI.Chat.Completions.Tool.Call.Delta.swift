public import IETF_RFC_8259
public import Ordinal

extension OpenAI.Chat.Completions.Tool.Call {
    public struct Delta: Sendable, Hashable {
        public var index: Ordinal

        public var id: String?

        public var name: String?

        public var arguments: String?

        public init(index: Ordinal, id: String? = nil, name: String? = nil, arguments: String? = nil) {
            self.index = index
            self.id = id
            self.name = name
            self.arguments = arguments
        }
    }
}

extension OpenAI.Chat.Completions.Tool.Call.Delta {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let fields = try OpenAI.Decode.Fields(json, "tool_calls")
        self.index = try fields.the("index", fields.ordinal)
        self.id = try fields.string("id")
        if let value = fields["function"] {
            let function = try OpenAI.Decode.Fields(value, "function")
            self.name = try function.string("name")
            self.arguments = try function.string("arguments")
        } else {
            self.name = nil
            self.arguments = nil
        }
    }

    public var json: IETF.RFC.`8259`.Value {
        var fields: [(key: String, value: IETF.RFC.`8259`.Value)] = [("index", OpenAI.Decode.json(index))]
        if let id {
            fields.append(("id", .string(id)))
            fields.append(("type", "function"))
        }
        var function: [(key: String, value: IETF.RFC.`8259`.Value)] = []
        if let name { function.append(("name", .string(name))) }
        if let arguments { function.append(("arguments", .string(arguments))) }
        if !function.isEmpty { fields.append(("function", .object(.init(function)))) }
        return .object(.init(fields))
    }
}
