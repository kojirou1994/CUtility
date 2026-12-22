import Testing
import SwiftExperimental

@Test()
func bulkAppend() throws {
  withTemporaryAllocation(byteCount: 10, alignment: MemoryLayout<Int>.alignment) { span in
    span.append(1)
    span.append(2)
    span.append(3)
    span.bulkAppend(capacity: 4) { span in
      span[0] = 4
      span[1] = 5
      span[2] = 6
      return 3
    }
    #expect(span.byteCount == 6)
    span.bytes.withUnsafeBytes { buffer in
      #expect(buffer.elementsEqual(1...6))
    }
  }
}
