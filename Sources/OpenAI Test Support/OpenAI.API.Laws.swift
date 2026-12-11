public import OpenAI

extension OpenAI.API {
    @frozen
    public enum Laws {}
}

extension OpenAI.API.Laws {
    public static func reads(_ call: OpenAI.API.Call) throws(HTTP.Router.Error) -> Bool {
        try HTTP.Law.reads(call, with: OpenAI.API.router)
    }
}
