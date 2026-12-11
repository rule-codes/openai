import Byte
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import IETF_RFC_9110
import Interface
import OpenAI
import OpenAI_Test_Support
import Testing

#if HTTPClient
    import HTTP_Client
    import HTTP_Client_Interface
#endif

extension OpenAI.API {
    @Suite
    struct Test {
        @Suite
        struct Unit {}

        @Suite
        struct Integration {}
    }
}

extension OpenAI.API {
    static let request = Completions.Request(model: "gpt-test", messages: [.user(.text("Hello!"))])

    static let completion = Completions.Completion(
        id: "chatcmpl-1",
        created: 1_694_268_190,
        model: "gpt-test",
        choices: [.init(index: 0, message: .init(content: "Hi."), finishReason: .stop)],
        usage: .init(promptTokens: 9, completionTokens: 2, totalTokens: 11)
    )

    static func content(_ request: HTTP.Router.Request) -> String {
        String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
    }
}

extension OpenAI.API.Test.Unit {
    @Test
    func `create is printed as POST /v1/chat/completions with the request as JSON and no stream`() throws {
        var request = OpenAI.API.request
        request.stream = true
        let call = OpenAI.API.Call.chat(.completions(.create(request)))
        let printed = try OpenAI.API.router.request(for: call)

        #expect(printed.method == .post)
        #expect(printed.target.reference == "/v1/chat/completions")
        #expect(printed.headers[.contentType].first?.text == "application/json")
        #expect(printed.headers[.accept].isEmpty)
        #expect(OpenAI.API.content(printed) == #"{"model":"gpt-test","messages":[{"role":"user","content":"Hello!"}]}"#)
        #expect(try OpenAI.API.router.call(for: printed) == .chat(.completions(.create(OpenAI.API.request))))
        #expect(try OpenAI.API.Laws.reads(.chat(.completions(.create(OpenAI.API.request)))))
    }

    @Test
    func `stream is printed as the same POST with stream true and Accept text/event-stream, and read back as stream`() throws {
        let call = OpenAI.API.Call.chat(.completions(.stream(OpenAI.API.request)))
        let printed = try OpenAI.API.router.request(for: call)

        #expect(printed.method == .post)
        #expect(printed.target.reference == "/v1/chat/completions")
        #expect(printed.headers[.accept].first?.text == "text/event-stream")
        #expect(
            OpenAI.API.content(printed)
                == #"{"model":"gpt-test","messages":[{"role":"user","content":"Hello!"}],"stream":true}"#
        )
        var streamed = OpenAI.API.request
        streamed.stream = true
        #expect(try OpenAI.API.router.call(for: printed) == .chat(.completions(.stream(streamed))))
    }
}

#if HTTPClient
    extension OpenAI.API.Test.Integration {
        @Test
        func `the root over a fake answers create with the completion`() async throws {
            let api = OpenAI.API(over: HTTP.Client.answered(by: OpenAI.API.served(.answering(OpenAI.API.completion))))

            #expect(try await api.chat.completions.create(OpenAI.API.request) == OpenAI.API.completion)
        }

        @Test
        func `a streamed fixture answer is read as a sequence of chunks, to [DONE]`() async throws {
            let body = Reference.Streaming.events.map { "data: \($0)\n\n" }.joined() + "data: ignored after the end\n\n"
            let client = HTTP.Client(
                streaming: .answered { _ in
                    IETF.RFC.`9110`.Message.Response(
                        status: .ok,
                        content: HTTP.Client.Body(chunks: [Array(body.utf8).map(Byte.init(bitPattern:))])
                    )
                }
            )
            var chunks: [Completions.Chunk] = []
            for try await chunk in try await OpenAI.API(over: client).chat.completions.stream(OpenAI.API.request) {
                chunks.append(chunk)
            }

            #expect(chunks.map { $0.choices.first?.delta.content } == ["", "Hello", nil])
            #expect(chunks.map { $0.choices.first?.finishReason } == [nil, nil, .stop])
        }

        @Test
        func `the chunks of a fake are served as server-sent events and read back`() async throws {
            let chunk = Completions.Chunk(
                id: "chatcmpl-1",
                created: 1,
                model: "gpt-test",
                choices: [.init(index: 0, delta: .init(content: "Hi"))]
            )
            let api = OpenAI.API(
                over: HTTP.Client(
                    streaming: .answered { request in
                        let response = await OpenAI.API.served(.answering(OpenAI.API.completion, chunks: [chunk, chunk]))(request)
                        return .init(
                            status: response.status,
                            headers: response.headers,
                            content: HTTP.Client.Body(chunks: [response.content ?? []])
                        )
                    }
                )
            )
            var chunks: [Completions.Chunk] = []
            for try await chunk in try await api.chat.completions.stream(OpenAI.API.request) { chunks.append(chunk) }

            #expect(chunks == [chunk, chunk])
        }

        @Test
        func `an event that is not a chunk ends the sequence with unreadable`() async throws {
            let body = "data: {\"id\":1}\n\n"
            let client = HTTP.Client(
                streaming: .answered { _ in
                    IETF.RFC.`9110`.Message.Response(
                        status: .ok,
                        content: HTTP.Client.Body(chunks: [Array(body.utf8).map(Byte.init(bitPattern:))])
                    )
                }
            )
            var chunks = try await OpenAI.API(over: client).chat.completions.stream(OpenAI.API.request).makeAsyncIterator()

            await #expect(throws: OpenAI.Failure.unreadable) { _ = try await chunks.next() }
        }

        @Test
        func `a refusal is the error of the body with the status`() async throws {
            let error = OpenAI.Error(message: "Slow down.", type: "rate_limit_exceeded")
            let api = OpenAI.API(
                over: HTTP.Client.answered(by: OpenAI.API.served(.failing(.refused(error, .init(429)))))
            )

            await #expect(throws: OpenAI.Failure.refused(error, .init(429))) {
                _ = try await api.chat.completions.create(OpenAI.API.request)
            }
            await #expect(throws: OpenAI.Failure.refused(nil, .init(429))) {
                _ = try await api.chat.completions.stream(OpenAI.API.request)
            }
        }

        @Test
        func `a refusal whose body is not an error keeps its status`() async throws {
            let api = OpenAI.API(
                over: HTTP.Client.answered { _ in
                    IETF.RFC.`9110`.Message.Response(status: .init(502), content: Array("<html>".utf8).map(Byte.init(bitPattern:)))
                }
            )

            await #expect(throws: OpenAI.Failure.refused(nil, .init(502))) {
                _ = try await api.chat.completions.create(OpenAI.API.request)
            }
        }

        @Test
        func `a client that throws is unreachable`() async throws {
            let api = OpenAI.API(over: HTTP.Client { _ throws(HTTP.Client.Error) in throw .unreachable })

            await #expect(throws: OpenAI.Failure.unreachable) { _ = try await api.chat.completions.create(OpenAI.API.request) }
        }
    }
#endif
