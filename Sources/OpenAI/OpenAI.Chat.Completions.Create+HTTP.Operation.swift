public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
public import HTTP_Router_Reply
import IETF_RFC_9110

extension OpenAI.Chat.Completions.Create: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .post
        "v1/chat/completions"
        HTTP.Body.Coded(HTTP.Body.JSON(OpenAI.Chat.Completions.Request.Body(streams: false)))
    }

    public static var reply: HTTP.Reply.Answer<HTTP.Reply.JSON<OpenAI.Coder<OpenAI.Chat.Completions.Completion>>, OpenAI.Failure.Refusal> {
        .init(HTTP.Reply.JSON(OpenAI.Coder()), or: OpenAI.Failure.refusal)
    }
}
