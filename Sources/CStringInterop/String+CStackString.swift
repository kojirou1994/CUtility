extension String {

  @export(implementation)
  @inline(always)
  public init<T>(cStackString: __shared T, isNullTerminated: Bool = true) {
    precondition(MemoryLayout<T>.size > 0)
    self = unsafe _withUnprotectedUnsafeBytes(of: cStackString) { buffer in
      if isNullTerminated {
        let cString = unsafe buffer.bindMemory(to: CChar.self).baseAddress.unsafelyUnwrapped
        unsafe assert(UTF8._nullCodeUnitOffset(in: cString) < buffer.count, "The C stack string is not null-terminated!")
        return unsafe String(cString: cString)
      } else {
        return unsafe String(decoding: buffer, as: UTF8.self)
      }
    }
  }

}
