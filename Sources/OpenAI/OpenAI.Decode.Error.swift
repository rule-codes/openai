public import IETF_RFC_8259

extension OpenAI.Decode {
    public enum Error: Swift.Error, Sendable, Equatable {
        case json(IETF.RFC.`8259`.Error)

        case missing(String)

        case mismatch(String)
    }
}
