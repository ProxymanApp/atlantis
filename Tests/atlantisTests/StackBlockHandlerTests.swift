import Foundation
import XCTest
import AtlantisTestSupport
@testable import Atlantis

/// Objective-C apps (e.g. the Intercom SDK) pass a block literal to receiveMessageWithCompletionHandler:, a stack block.
/// The swizzled method gets it before URLSession copies it, so the wrapper must keep a copy, not the stack block.
/// Without the copy, calling the wrapper after the caller returns crashes (EXC_BAD_ACCESS)
final class StackBlockHandlerTests: XCTestCase {

    private typealias ReceiveHandler = @convention(block) (NSObject?, NSError?) -> Void
    private typealias CompletionHandler = @convention(block) (NSError?) -> Void

    func testReceiveMessageWrapperCopiesStackBlock() throws {
        let calls = NSMutableArray()
        var wrapper: AnyObject?
        StackBlocks.passReceiveHandlerCapturing(42, calls: calls) { pointer in
            let handler = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
            XCTAssertEqual(NSStringFromClass(type(of: handler)), "__NSStackBlock__")
            wrapper = AtlantisHelper.swizzleWebSocketReceiveMessage(withCompleteHandler: handler, responseHandler: nil)
        }
        StackBlocks.overwriteStack()

        let wrapperHandler = try XCTUnwrap(wrapper)
        unsafeBitCast(wrapperHandler, to: ReceiveHandler.self)(nil, nil)

        XCTAssertEqual(calls as? [Int], [42])
    }

    func testNetworkLoaderCompletionWrapperCopiesStackBlock() throws {
        let injector = NetworkInjector()
        let calls = NSMutableArray()
        var wrapper: AnyObject?
        StackBlocks.passCompletionHandlerCapturing(42, calls: calls) { pointer in
            let handler = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
            XCTAssertEqual(NSStringFromClass(type(of: handler)), "__NSStackBlock__")
            wrapper = injector.wrapNetworkLoaderWebSocketHandler(task: NSObject(), handler: handler)
        }
        StackBlocks.overwriteStack()

        let wrapperHandler = try XCTUnwrap(wrapper)
        unsafeBitCast(wrapperHandler, to: CompletionHandler.self)(nil)

        XCTAssertEqual(calls as? [Int], [42])
    }
}
