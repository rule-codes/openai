public import Byte
import WHATWG_HTML
public import WHATWG_HTML_Server_Sent_Events

extension OpenAI.Chat.Completions {
    public struct Chunks: Sendable {
        let events: WHATWG.HTML.Event.Stream.Events<OpenAI.Failure>

        public init<Bytes: AsyncSequence & Sendable>(_ body: Bytes) where Bytes.Element == [Byte] {
            self.events = .init(body.map { chunk in chunk.map(\.bitPattern) }) { _ in .unreachable }
        }

        public init(_ chunks: [OpenAI.Chat.Completions.Chunk]) {
            let body =
                chunks.map { OpenAI.Chat.Completions.Stream.Event.chunk($0).event.bytes }
                + [OpenAI.Chat.Completions.Stream.Event.done.event.bytes]
            self.events = .init {
                var pending = body[...]
                return .init { () throws(OpenAI.Failure) -> [UInt8]? in pending.popFirst() }
            }
        }
    }
}

extension OpenAI.Chat.Completions.Chunks: AsyncSequence {
    public typealias Element = OpenAI.Chat.Completions.Chunk

    public typealias Failure = OpenAI.Failure

    public func makeAsyncIterator() -> Iterator {
        Iterator(events: events.makeAsyncIterator())
    }
}
