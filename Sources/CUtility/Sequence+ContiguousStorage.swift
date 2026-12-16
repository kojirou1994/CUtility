import SwiftFix

extension Sequence where Element: BitwiseCopyable {
  /// copy elements to stack
  /// - Parameters:
  ///   - capacity: element capacity
  ///   - body: maybe called multiple times
  @export(implementation)
  public func withContiguousStorageSegments<E: Error>(capacity: Int, _ body: (_ buffer: UnsafeBufferPointer<Element>) throws(E) -> Void) throws(E) {
    precondition(capacity > 0)

    try withUnsafeTemporaryAllocation(of: Element.self, capacity: capacity) { stackBuffer throws(E) in
      var iterator = self.makeIterator()
      var currentOffset = 0

      while let value = iterator.next() {
        unsafe stackBuffer[currentOffset] = value
        currentOffset += 1
        if currentOffset == capacity {
          unsafe try body(.init(stackBuffer))
          currentOffset = 0
        }
      }
      if currentOffset > 0 {
        unsafe try body(.init(rebasing: stackBuffer.prefix(currentOffset)))
      }
    }
  }
}
