import Byte
import Cardinal
import IETF_RFC_8259
import Ordinal

extension OpenAI.Decode {
    struct Fields {
        let object: IETF.RFC.`8259`.Object

        init(_ value: IETF.RFC.`8259`.Value, _ name: String) throws(OpenAI.Decode.Error) {
            guard let object = value.object else { throw .mismatch(name) }
            self.object = object
        }
    }
}

extension OpenAI.Decode.Fields {
    subscript(_ key: String) -> IETF.RFC.`8259`.Value? {
        guard let value = object[key], !value.isNull else { return nil }
        return value
    }

    func required(_ key: String) throws(OpenAI.Decode.Error) -> IETF.RFC.`8259`.Value {
        guard let value = self[key] else { throw .missing(key) }
        return value
    }

    func string(_ key: String) throws(OpenAI.Decode.Error) -> String? {
        guard let value = self[key] else { return nil }
        guard let string = value.string else { throw .mismatch(key) }
        return string
    }

    func cardinal(_ key: String) throws(OpenAI.Decode.Error) -> Cardinal? {
        guard let value = self[key] else { return nil }
        guard let int = value.number?.int else { throw .mismatch(key) }
        do throws(Cardinal.Error) {
            return try Cardinal(int)
        } catch {
            throw .mismatch(key)
        }
    }

    func ordinal(_ key: String) throws(OpenAI.Decode.Error) -> Ordinal? {
        guard let value = self[key] else { return nil }
        guard let int = value.number?.int else { throw .mismatch(key) }
        do throws(Ordinal.Error) {
            return try Ordinal(int)
        } catch {
            throw .mismatch(key)
        }
    }

    func double(_ key: String) throws(OpenAI.Decode.Error) -> Double? {
        guard let value = self[key] else { return nil }
        guard let number = value.number else { throw .mismatch(key) }
        return number.double
    }

    func bool(_ key: String) throws(OpenAI.Decode.Error) -> Bool? {
        guard let value = self[key] else { return nil }
        guard let bool = value.bool else { throw .mismatch(key) }
        return bool
    }

    func array(_ key: String) throws(OpenAI.Decode.Error) -> IETF.RFC.`8259`.Array? {
        guard let value = self[key] else { return nil }
        guard let array = value.array else { throw .mismatch(key) }
        return array
    }

    func the<T>(
        _ key: String,
        _ read: (String) throws(OpenAI.Decode.Error) -> T?
    ) throws(OpenAI.Decode.Error) -> T {
        guard let value = try read(key) else { throw .missing(key) }
        return value
    }
}

extension OpenAI.Decode {
    static func json(_ count: Cardinal) -> IETF.RFC.`8259`.Value {
        do throws(Cardinal.Error) {
            return .number(.init(try Int(count)))
        } catch {
            let text = count.description
            return .number(.init(UInt64(text) ?? .max, original: .init([Byte](utf8: text))))
        }
    }

    static func json(_ position: Ordinal) -> IETF.RFC.`8259`.Value {
        guard let int = Int(exactly: position) else {
            let text = position.description
            return .number(.init(UInt64(text) ?? .max, original: .init([Byte](utf8: text))))
        }
        return .number(.init(int))
    }
}
