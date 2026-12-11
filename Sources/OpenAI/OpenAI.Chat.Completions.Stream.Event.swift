public import WHATWG_HTML
public import WHATWG_HTML_Server_Sent_Events

extension OpenAI.Chat.Completions.Stream {
    public enum Event: Sendable, Hashable {
        case chunk(OpenAI.Chat.Completions.Chunk)

        case done
    }
}

extension OpenAI.Chat.Completions.Stream.Event {
    public init(data: String) throws(OpenAI.Decode.Error) {
        self =
            if data == OpenAI.Chat.Completions.Stream.done {
                .done
            } else {
                .chunk(try .init(bytes: Array(data.utf8)))
            }
    }

    public var data: String {
        switch self {
        case .chunk(let chunk): String(decoding: chunk.bytes, as: UTF8.self)

        case .done: OpenAI.Chat.Completions.Stream.done
        }
    }
}

extension OpenAI.Chat.Completions.Stream.Event {
    public var event: WHATWG.HTML.Event.Stream.Event {
        WHATWG.HTML.Event.Stream.Event(data: data)
    }
}
