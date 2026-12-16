import CUtility

extension String: SyscallValue {

  @inlinable
  public init<E: Error>(bytesCapacity capacity: Int, initializingBufferWith initializer: (UnsafeMutableRawBufferPointer) throws(E) -> Int) throws(E) {

    func initBody(_ buffer: UnsafeMutableBufferPointer<UInt8>) throws(E) -> Int {
      let realCount = try initializer(.init(buffer))
      if realCount > 0, buffer[realCount-1] == 0 {
        // remove trailing \0
        return realCount-1
      }
      return realCount
    }

    self = try String(unsafeUninitializedCapacity: capacity, initializingUTF8With: initBody)
  }
  
}
