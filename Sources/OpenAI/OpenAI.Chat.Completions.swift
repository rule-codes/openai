public import HTTP
public import HTTP_Router_Interface
public import Interface

extension OpenAI.Chat {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    @frozen public struct Completions: Completions.Interface, Sendable {
        public protocol Interface {
            func stream(
                _ request: OpenAI.Chat.Completions.Request
            ) async throws(OpenAI.Failure) -> OpenAI.Chat.Completions.Chunks

            func create(
                _ request: OpenAI.Chat.Completions.Request
            ) async throws(OpenAI.Failure) -> OpenAI.Chat.Completions.Completion
        }
    }
}

extension OpenAI.Chat.Completions: HTTP.Interface {}
