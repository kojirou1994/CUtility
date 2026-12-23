import Testing
import SwiftExperimental

@Test()
func bulkAppend() throws {
  withTemporaryAllocation(byteCount: 10, alignment: MemoryLayout<Int>.alignment) { span in
    span.append(1)
    span.append(2)
    span.append(3)
    let requiedCapacity = 4
    span.bulkAppend(capacity: requiedCapacity) { span in
      span[0] = 4
      span[1] = 5
      span[2] = 6
      #expect(span.byteCount == requiedCapacity)
      return 3
    }
    #expect(span.byteCount == 6)
    span.bytes.withUnsafeBytes { buffer in
      #expect(buffer.elementsEqual(1...6))
    }
  }

  withTemporaryAllocation(of: Int.self, capacity: 10) { span in
    span.append(1)
    span.append(2)
    span.append(3)
    let requiedCapacity = 4
    span.bulkAppend(capacity: requiedCapacity) { span in
      span[0] = 4
      span[1] = 5
      span[2] = 6
      #expect(span.count == requiedCapacity)
      return 3
    }
    #expect(span.count == 6)
    span.span.withUnsafeBufferPointer { buffer in
      #expect(buffer.elementsEqual(1...6))
    }
  }
}
