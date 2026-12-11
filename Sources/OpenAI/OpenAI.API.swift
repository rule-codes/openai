public import HTTP
public import HTTP_Router_Interface
public import Interface

extension OpenAI {
    @Interface
    @frozen public struct API: API.Interface, Sendable {
        public protocol Interface {
            var chat: OpenAI.Chat.API { get }
        }
    }
}

extension OpenAI.API: HTTP.Interface {}
