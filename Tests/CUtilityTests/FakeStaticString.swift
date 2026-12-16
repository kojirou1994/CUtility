import Testing
import CStringInterop
import Foundation

@Test()
func fakeSSS() throws {
  let str = "ABCDEFG"
  try str.withCString { cptr in
    let fakeSCS = StaticCString(cString: cptr)
    let fakeSS = fakeSCS.native
    try #require(fakeSS.hasPointerRepresentation)
    try #require(fakeSS.isASCII)
    try #require(fakeSS.utf8Start == cptr)
    try #require(fakeSS.utf8CodeUnitCount == strlen(cptr))
  }
}
