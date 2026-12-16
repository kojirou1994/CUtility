#if !$Embedded
import Foundation

extension Data: SyscallValue {

  @inlinable
  public init<E: Error>(bytesCapacity capacity: Int, initializingBufferWith initializer: (UnsafeMutableRawBufferPointer) throws(E) -> Int) throws(E) {
    var temp = Data(count: capacity)
    let realCount = try temp.withUnsafeMutableBytes { buffer throws(E) in
      try initializer(buffer)
    }
    temp.count = realCount
    self = temp
  }

}
#endif
