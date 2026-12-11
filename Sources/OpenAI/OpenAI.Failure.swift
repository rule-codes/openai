public import IETF_RFC_9110

extension OpenAI {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case refused(OpenAI.Error?, IETF.RFC.`9110`.Status)
        case unreachable
        case unreadable
    }
}
