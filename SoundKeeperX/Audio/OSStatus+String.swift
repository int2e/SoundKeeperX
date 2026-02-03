import Foundation

// EN: Convert OSStatus to readable string.
// ZH: 将 OSStatus 转为可读字符串。
func osStatusString(_ status: OSStatus) -> String {
    if status == noErr { return "noErr" }
    let n = UInt32(bitPattern: status)
    let chars: [UInt8] = [
        UInt8((n >> 24) & 0xFF),
        UInt8((n >> 16) & 0xFF),
        UInt8((n >> 8) & 0xFF),
        UInt8(n & 0xFF)
    ]

    let isPrintable = chars.allSatisfy { $0 >= 32 && $0 <= 126 }
    if isPrintable {
        let string = String(bytes: chars, encoding: .macOSRoman) ?? "????"
        return "\(string) (\(status))"
    }
    return String(status)
}
