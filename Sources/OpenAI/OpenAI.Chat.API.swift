public import HTTP
public import HTTP_Router_Interface
public import Interface

extension OpenAI.Chat {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var completions: OpenAI.Chat.Completions { get }
        }
    }
}

extension OpenAI.Chat.API: HTTP.Interface {}
