public import IETF_RFC_8259

extension OpenAI {
    public struct Error: Swift.Error, Sendable, Hashable {
        public var message: String

        public var type: String

        public var param: String?

        public var code: String?

        public init(message: String, type: String, param: String? = nil, code: String? = nil) {
            self.message = message
            self.type = type
            self.param = param
            self.code = code
        }
    }
}

extension OpenAI.Error {
    public init(json: IETF.RFC.`8259`.Value) throws(OpenAI.Decode.Error) {
        let body = try OpenAI.Decode.Fields(json, "error")
        let fields = try OpenAI.Decode.Fields(body.required("error"), "error")
        self.message = try fields.the("message", fields.string)
        self.type = try fields.the("type", fields.string)
        self.param = try fields.string("param")
        self.code = try fields.string("code")
    }

    public init(bytes: [UInt8]) throws(OpenAI.Decode.Error) {
        let json = try OpenAI.Decode.parse(bytes)
        try self.init(json: json)
    }

    public var json: IETF.RFC.`8259`.Value {
        [
            "error": [
                "message": .string(message),
                "type": .string(type),
                "param": param.map { .string($0) } ?? .null,
                "code": code.map { .string($0) } ?? .null,
            ]
        ]
    }

    public var bytes: [UInt8] { IETF.RFC.`8259`.Encode.encode(json) }
}
