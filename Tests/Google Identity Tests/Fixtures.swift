import Byte

func text(_ bytes: [Byte]?) -> String {
    String(decoding: (bytes ?? []).map(\.bitPattern), as: UTF8.self)
}

func bytes(_ count: Int, from start: Int = 0) -> [Byte] {
    (start..<start + count).map { Byte(UInt8(truncatingIfNeeded: $0)) }
}
