
extension Sequence where Element: BitwiseCopyable {
  /// copy elements to temp contiguous storage if not provided
  /// - Parameters:
  ///   - capacity: element capacity for temp storage
  ///   - body: maybe called multiple times, elements is always non-empty
  @export(implementation)
  @inline(always)
  public func withContiguousStorageSegments<E: Error>(capacity: Int, _ body: (_ elements: Span<Element>) throws(E) -> Void) throws(E) {
    precondition(capacity > 0)

    let done: Void? = try _segmentsLoopFast(body)
    if done != nil {
      return
    }

    try withTemporaryAllocation(of: Element.self, capacity: capacity) { span throws(E) in
      try _segmentsLoop(span: &span, body)
    }
  }

  @available(*, unavailable, message: "too hard to use")
  @available(anyAppleOS 26.0, *)
  @export(implementation)
  @inline(always)
  public func withContiguousStackSegments<let count: Int, E: Error>(_ type: InlineArray<count, Element>.Type = InlineArray<count, Element>.self, _ body: (_ elements: Span<Element>) throws(E) -> Void) throws(E) {
    precondition(count > 0)

    let done: Void? = try _segmentsLoopFast(body)
    if done != nil {
      return
    }

    _ = try InlineArray<count, Element> { span throws(E) in
      try _segmentsLoop(span: &span, body)
      unsafe span.withUnsafeMutableBufferPointer { _, initializedCount in
        initializedCount = count
      }
    }

  }

  @export(implementation)
  @inline(always)
  private func _segmentsLoop<E: Error>(span: inout OutputSpan<Element>,_ body: (_ elements: Span<Element>) throws(E) -> Void) throws(E) {
    var iterator = self.makeIterator()

    while let value = iterator.next() {
      span.append(value)
      if span.isFull {
        try body(span.span)
        span.removeAll()
      }
    }
    if !span.isEmpty {
      try body(span.span)
    }
  }

  // TODO: provide slices with capacity
  @export(implementation)
  @inline(always)
  private func _segmentsLoopFast<E: Error>(_ body: (_ elements: Span<Element>) throws(E) -> Void) throws(E) -> Void? {
    try withContiguousStorageIfAvailableTyped { buffer throws(E) in
      if buffer.isEmpty {
        return
      }
      try unsafe body(buffer.span)
    }
  }
}
