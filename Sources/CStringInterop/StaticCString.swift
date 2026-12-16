@safe public struct StaticCString: @unchecked Sendable {

  @export(implementation)
  @inline(always)
  public init(cString: UnsafePointer<CChar>) {
    unsafe self.cString = unsafe cString
  }
  
  /// don't release the string
  public let cString: UnsafePointer<CChar>
  
  /// copy a new string
  @export(implementation)
  @inline(always)
  public var string: String {
    unsafe String(cString: cString)
  }

}

#if !$Embedded
extension StaticCString: CVarArg {
  @export(implementation)
  @inline(always)
  public var _cVarArgEncoding: [Int] {
    unsafe cString._cVarArgEncoding
  }
}
#endif

extension StaticCString: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(cString)
  }
}

extension StaticCString {
  @export(implementation)
  @inline(always)
  @unsafe
  public static func toNative(_ cString: Self) -> StaticString {
    let length = unsafe UTF8._nullCodeUnitOffset(in: cString.cString)
    let buffer = unsafe UnsafeRawBufferPointer(start: cString.cString, count: length)
    let isASCII = unsafe buffer.allSatisfy { Unicode.ASCII.isASCII($0) }
    unsafe assert(String(decoding: buffer, as: UTF8.self).utf8.elementsEqual(buffer), "cString contains ill-formed UTF-8 code unit sequences")
    let fakeV = unsafe (cString.cString, length, isASCII ? (0x2 as UInt8) : (0x0 as UInt8))
    return unsafe unsafeBitCast(fakeV, to: StaticString.self)
  }

  @export(implementation)
  @inline(always)
  @unsafe
  public var native: StaticString {
    unsafe Self.toNative(self)
  }
}
