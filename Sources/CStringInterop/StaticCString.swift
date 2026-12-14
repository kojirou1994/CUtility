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

extension StaticCString: Hashable {
  @export(implementation)
  @inline(always)
  public func hash(into hasher: inout Hasher) {
    unsafe hasher.combine(bytes: UnsafeRawBufferPointer(start: cString, count: UTF8._nullCodeUnitOffset(in: cString)))
  }
}

extension StaticCString: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(cString)
  }
}
