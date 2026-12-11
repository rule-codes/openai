public import OpenAI

extension OpenAI.API {
    public static func answering(
        _ completion: OpenAI.Chat.Completions.Completion,
        chunks: [OpenAI.Chat.Completions.Chunk] = []
    ) -> Self {
        Self(
            chat: OpenAI.Chat.API(
                completions: OpenAI.Chat.Completions(
                    stream: { _ throws(OpenAI.Failure) in OpenAI.Chat.Completions.Chunks(chunks) },
                    create: { _ throws(OpenAI.Failure) in completion }
                )
            )
        )
    }

    public static func failing(_ failure: OpenAI.Failure) -> Self {
        Self(
            chat: OpenAI.Chat.API(
                completions: OpenAI.Chat.Completions(
                    stream: { _ throws(OpenAI.Failure) in throw failure },
                    create: { _ throws(OpenAI.Failure) in throw failure }
                )
            )
        )
    }

    public static func served(_ api: OpenAI.API) -> @Sendable (HTTP.Router.Request) async -> HTTP.Router.Response {
        { request in await HTTP.answer(request, with: api) }
    }
}
