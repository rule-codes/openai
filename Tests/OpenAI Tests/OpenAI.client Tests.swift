#if HTTPClient
    import Byte
    import HTTP
    import HTTP_Client
    import HTTP_Client_Interface
    import HTTP_Router
    import HTTP_Router_Interface
    import IETF_RFC_3986
    import IETF_RFC_9110
    import OpenAI
    import OpenAI_HTTP_Client
    import OpenAI_Test_Support
    import Synchronization
    import Testing

    extension OpenAI.Failure {
        @Suite
        struct Test {
            @Suite
            struct Integration {}
        }
    }

    extension OpenAI.Failure.Test.Integration {
        @Test
        func `the client sends each call to OpenAI's origin with the bearer key`() async throws {
            let asked = Mutex<[HTTP.Router.Request]>([])
            let fake = OpenAI.API.served(.answering(OpenAI.API.completion))
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await fake(request)
            }
            let openAI = OpenAI.API(over: try OpenAI.client(key: "sk-test", over: network))

            #expect(try await openAI.chat.completions.create(OpenAI.API.request) == OpenAI.API.completion)
            let request = try #require(asked.withLock { $0.first })
            #expect(request.target.reference == "https://api.openai.com/v1/chat/completions")
            #expect(request.headers[.authorization].first?.text == "Bearer sk-test")
        }

        @Test
        func `another provider is the same interface over a client with its origin`() async throws {
            let asked = Mutex<[HTTP.Router.Request]>([])
            let fake = OpenAI.API.served(.answering(OpenAI.API.completion))
            let network = HTTP.Client.answered { request in
                asked.withLock { $0.append(request) }
                return await fake(request)
            }
            let origin = try IETF.RFC.`3986`.URI("https://models.example.com")
            let other = OpenAI.API(over: try OpenAI.client(key: "k", origin: origin, over: network))

            _ = try await other.chat.completions.create(OpenAI.API.request)
            #expect(asked.withLock { $0.map(\.target.reference) } == ["https://models.example.com/v1/chat/completions"])
        }
    }
#endif
