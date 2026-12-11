#if HTTPClient
    public import HTTP
    public import HTTP_Client
    public import IETF_RFC_3986
    public import IETF_RFC_9110
    public import OpenAI

    extension OpenAI {
        public static var origin: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://api.openai.com") }

        public static func client(
            key: String,
            origin: IETF.RFC.`3986`.URI = OpenAI.origin,
            over client: HTTP.Client
        ) throws(IETF.RFC.`9110`.Field.Error) -> HTTP.Client {
            try client
                .origin(origin)
                .bearer(key)
        }
    }
#endif
