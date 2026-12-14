public protocol CStringConvertible: ~Copyable, ~Escapable {
  @safe
  func withUnsafeCString<R: ~Copyable, E: Error>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R
}

extension String: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(self)
  }
}

import SwiftFix

// use with
// typealias StringLiteralType = StaticString
extension StaticString: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    if hasPointerRepresentation {
      return try unsafe body(UnsafeRawPointer(utf8Start).assumingMemoryBound(to: CChar.self))
    } else {
      // copy to stack!
      var result: Result<R, E>!
      withUTF8Buffer { utf8 in
        withUnsafeTemporaryAllocation(of: UInt8.self, capacity: utf8.count + 1) { string in
          _ = unsafe string.initialize(from: utf8)
          unsafe string[utf8.count] = 0
          result = .init { () throws(E) -> R in
            try unsafe body(UnsafeRawPointer(string.baseAddress!).assumingMemoryBound(to: CChar.self))
          }
        }
      }
      return try result.get()
    }
  }
}

extension UnsafeRawPointer: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(self.assumingMemoryBound(to: CChar.self))
  }
}

extension UnsafeMutableRawPointer: CStringConvertible {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(self.assumingMemoryBound(to: CChar.self))
  }
}

extension UnsafePointer: CStringConvertible where Pointee == CChar {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(self)
  }
}

extension UnsafeMutablePointer: CStringConvertible where Pointee == CChar {
  @export(implementation)
  @inline(always)
  public func withUnsafeCString<R, E>(_ body: (UnsafePointer<CChar>) throws(E) -> R) throws(E) -> R where E : Error, R : ~Copyable {
    try unsafe body(self)
  }
}
