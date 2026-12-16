@export(implementation)
@inline(always)
public func toTypedThrows<Result: ~Copyable, E: Error>(_ error: E.Type, _ body: () throws(any Error) -> Result) throws(E) -> Result {
  do {
    return try body()
  } catch let e as E {
    throw e
  } catch {
    fatalError()
  }
}

extension Sequence {
  @export(implementation) @inline(always)
  @safe
  public func withContiguousStorageIfAvailableTyped<R: ~Copyable, E: Error>(_ body: (_ buffer: UnsafeBufferPointer<Element>) throws(E) -> R) throws(E) -> R? {
    var result: Result<R, E>?
    withContiguousStorageIfAvailable { buffer in
      result = .init { () throws(E) in
        try unsafe body(buffer)
      }
    }
    return try result?.get()
  }
}
