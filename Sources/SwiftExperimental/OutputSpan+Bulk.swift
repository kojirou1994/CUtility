/// append directly to buffer
/// - Parameters:
///   - capacity: freeCapacity required
///   - body: returns bytes written
extension OutputRawSpan {
  @export(implementation)
  @inline(always)
  public mutating func bulkAppend<E: Error>(capacity: Int, _ body: (inout MutableRawSpan) throws(E) -> Int) throws(E) {
    precondition(self.freeCapacity >= capacity)
    try unsafe withUnsafeMutableBytes { buffer, initializedCount throws(E) in
      let slice = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer.dropFirst(initializedCount).prefix(capacity))
      var span = unsafe slice.mutableBytes
      initializedCount += try body(&span)
    }
  }
}

extension OutputSpan {
  @export(implementation)
  @inline(always)
  public mutating func bulkAppend<E: Error>(capacity: Int, _ body: (inout MutableSpan<Element>) throws(E) -> Int) throws(E) {
    precondition(self.freeCapacity >= capacity)
    try unsafe withUnsafeMutableBufferPointer { buffer, initializedCount throws(E) in
      let slice = unsafe UnsafeMutableBufferPointer(rebasing: buffer.dropFirst(initializedCount).prefix(capacity))
      var span = unsafe slice.mutableSpan
      initializedCount += try body(&span)
    }
  }
}
