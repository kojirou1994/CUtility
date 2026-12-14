/// read-only referenced c-string
@safe
public struct ReferenceCString: Copyable, BitwiseCopyable, ~Escapable, @unchecked Sendable {

  @_lifetime(borrow cString)
  @export(implementation)
  @inline(always)
  public init(cString: UnsafePointer<CChar>) {
    unsafe self.cString = unsafe cString
  }

  @usableFromInline
  let cString: UnsafePointer<CChar>

  /// copy a new string
  @export(implementation)
  @inline(always)
  public var string: String {
    unsafe String(cString: cString)
  }

  /// strlen, O(n)
  @export(implementation)
  @inline(always)
  public var length: Int {
    unsafe UTF8._nullCodeUnitOffset(in: cString)
  }

}

extension ReferenceCString: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(cString)
  }
}
