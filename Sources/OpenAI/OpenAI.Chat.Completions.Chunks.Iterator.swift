import WHATWG_HTML
public import WHATWG_HTML_Server_Sent_Events

extension OpenAI.Chat.Completions.Chunks {
    public struct Iterator {
        var events: WHATWG.HTML.Event.Stream.Events<OpenAI.Failure>.Iterator

        var ended = false
    }
}

extension OpenAI.Chat.Completions.Chunks.Iterator: AsyncIteratorProtocol {
    public typealias Element = OpenAI.Chat.Completions.Chunk

    public typealias Failure = OpenAI.Failure

    public mutating func next() async throws(OpenAI.Failure) -> OpenAI.Chat.Completions.Chunk? {
        while !ended {
            guard let event = try await events.next() else {
                ended = true
                return nil
            }
            guard let data = event.data else { continue }
            let decoded: OpenAI.Chat.Completions.Stream.Event
            do throws(OpenAI.Decode.Error) {
                decoded = try .init(data: data)
            } catch {
                ended = true
                throw .unreadable
            }
            switch decoded {
            case .chunk(let chunk):
                return chunk

            case .done:
                ended = true
            }
        }
        return nil
    }
}
