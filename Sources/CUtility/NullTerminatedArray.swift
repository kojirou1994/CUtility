@unsafe public struct NullTerminatedArray<T>: @unsafe Sequence, @unsafe IteratorProtocol {

  @usableFromInline
  internal var current: UnsafePointer<T?>

  @export(implementation) @inline(always)
  public init(_ pointer: UnsafePointer<T?>) {
    unsafe current = pointer
  }

  @export(implementation) @inline(always)
  public mutating func next() -> UnsafePointer<T>? {
    if _slowPath(unsafe current.pointee == nil) {
      return nil
    }
    defer {
      unsafe current = current.successor()
    }
    return unsafe UnsafeRawPointer(current).assumingMemoryBound(to: T.self)
  }

}

@unsafe
public struct NullKeyPathTerminatedArray<T, R>: @unsafe Sequence, @unsafe IteratorProtocol {

  @usableFromInline
  internal var current: UnsafePointer<T>
  @usableFromInline
  internal let keypath: KeyPath<T, R?>

  @export(implementation) @inline(always)
  public init(_ pointer: UnsafePointer<T>, keypath: KeyPath<T, R?>) {
    unsafe current = pointer
    unsafe self.keypath = keypath
  }

  @export(implementation) @inline(always)
  public mutating func next() -> UnsafePointer<T>? {
    if _slowPath(unsafe current.pointee[keyPath: keypath] == nil) {
      return nil
    }
    defer {
      unsafe current = current.successor()
    }
    return unsafe current
  }

}
