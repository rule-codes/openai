import Coder
public import JSON

extension OpenAI.Chat.Completions.Request {
    @frozen public struct Body: Sendable {
        public let streams: Bool

        public init(streams: Bool) {
            self.streams = streams
        }
    }
}

extension OpenAI.Chat.Completions.Request.Body: JSON.Coding {
    public typealias Input = JSON.Span.Stream

    public typealias Output = OpenAI.Chat.Completions.Request

    public typealias Buffer = [UInt8]

    public typealias Failure = JSON.Error

    public func parse(_ input: inout JSON.Span.Stream) throws(JSON.Error) -> OpenAI.Chat.Completions.Request {
        let request = try OpenAI.Coder<OpenAI.Chat.Completions.Request>().parse(&input)
        guard (request.stream == true) == streams else {
            throw .typeMismatch(expected: streams ? "stream: true" : "no stream", got: "\(request.stream as Bool?)")
        }
        return request
    }

    public func serialize(
        _ output: borrowing OpenAI.Chat.Completions.Request,
        into buffer: inout [UInt8]
    ) throws(JSON.Error) {
        var request = copy output
        request.stream = streams ? true : nil
        try OpenAI.Coder<OpenAI.Chat.Completions.Request>().serialize(request, into: &buffer)
    }
}
