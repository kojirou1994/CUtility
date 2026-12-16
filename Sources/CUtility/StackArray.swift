@available(*, deprecated, message: "Use InlineArray")
public struct StackArray<Value, Element> {
  public var value: Value

  @export(implementation)
  @inline(always)
  public init(value: consuming Value, _ type: Element.Type = Element.self) {
    precondition(MemoryLayout<Value>.stride > 0)
    precondition(MemoryLayout<Element>.stride > 0)
    precondition(MemoryLayout<Value>.stride % MemoryLayout<Element>.stride == 0)
    self.value = value
    precondition(!isEmpty, "Meaningless empty array")
  }
}

@available(*, deprecated)
extension StackArray: Collection, RandomAccessCollection {

  @export(implementation)
  @inline(always)
  public var count: Int {
    MemoryLayout<Value>.stride / MemoryLayout<Element>.stride
  }

  @export(implementation)
  @inline(always)
  public var startIndex: Int { 0 }

  @export(implementation)
  @inline(always)
  public var endIndex: Int { count }

  public subscript(i: Int) -> Element {
    @export(implementation)
    @inline(always)
    get {
      precondition(i >= 0 && i < count, "Index out of range")
      return unsafe _withUnprotectedUnsafeBytes(of: value) { buffer in
        unsafe buffer.baseAddress!.assumingMemoryBound(to: Element.self)[i]
      }
    }
  }

  @export(implementation)
  @inline(always)
  public func index(after i: Int) -> Int { i + 1 }

  @export(implementation)
  @inline(always)
  public func index(before i: Int) -> Int { i - 1 }
}

@available(*, deprecated)
public typealias CStackArray4<Element> = StackArray<(Element, Element, Element, Element), Element>
