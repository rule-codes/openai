public import Byte
public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
import HTTP_Router_JSON
import IETF_RFC_9110
import WHATWG_HTML_Server_Sent_Events

extension OpenAI.Chat.Completions.Stream: HTTP.Streamed {
    public static var route: HTTP.Route<Input> {
        .post
        "v1/chat/completions"
        HTTP.Header.Exact(.accept, .init(unchecked: "text/event-stream"))
        HTTP.Body.Coded(HTTP.Body.JSON(OpenAI.Chat.Completions.Request.Body(streams: true)))
    }

    public static func output<Chunks: AsyncSequence & Sendable>(
        reading response: HTTP.Message.Response<Chunks>
    ) throws(OpenAI.Failure) -> OpenAI.Chat.Completions.Chunks where Chunks.Element == [Byte] {
        guard !response.status.isClientError, !response.status.isServerError else {
            throw .refused(nil, response.status)
        }
        guard let content = response.content else { throw .unreadable }
        return OpenAI.Chat.Completions.Chunks(content)
    }

    public static func response(
        writing output: consuming OpenAI.Chat.Completions.Chunks
    ) async throws(HTTP.Router.Error) -> HTTP.Router.Response {
        var content: [UInt8] = []
        do throws(OpenAI.Failure) {
            for try await chunk in output {
                content += OpenAI.Chat.Completions.Stream.Event.chunk(chunk).event.bytes
            }
        } catch {
            throw .unprintable
        }
        content += OpenAI.Chat.Completions.Stream.Event.done.event.bytes
        return .init(
            status: .ok,
            headers: [HTTP.Field(name: .contentType, value: .init(unchecked: "text/event-stream"))],
            content: content.map(Byte.init(bitPattern:))
        )
    }
}
