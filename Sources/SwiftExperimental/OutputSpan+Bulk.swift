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
      let slice = unsafe UnsafeMutableRawBufferPointer(rebasing: buffer.dropFirst(initializedCount))
      var span = unsafe slice.mutableBytes
      initializedCount += try body(&span)
    }
  }
}
