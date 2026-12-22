#if os(iOS)
import UIKit
import XCTest
@testable import SwiftTerm

@MainActor
final class IOSViewReleaseTests: XCTestCase {
    /// Fulfills when the view it is attached to is deallocated.
    private final class Gone {
        let done: XCTestExpectation
        init(_ done: XCTestExpectation) { self.done = done }
        deinit { done.fulfill() }
    }
    nonisolated(unsafe) private static let goneKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

    /// The display link must not keep a view whose owner drops it
    /// without `updateUiClosed()`. A draw queued at setup holds the view
    /// for one frame, so the test waits for the end of the view.
    func testADroppedViewLeavesMemory() async {
        let gone = expectation(description: "the view is gone")
        autoreleasepool {
            let view = TerminalView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
            objc_setAssociatedObject(view, Self.goneKey, Gone(gone), .OBJC_ASSOCIATION_RETAIN)
        }
        await fulfillment(of: [gone], timeout: 5)
    }
}
#endif
