#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Objective-C callers can pass a block literal to an API that takes a block, e.g. -[NSURLSessionWebSocketTask receiveMessageWithCompletionHandler:].
/// The literal is a stack block, and the callee must copy it if it keeps it.
@interface StackBlocks : NSObject

/// Pass a stack block `^(id message, NSError *error)` to `body`, the shape of the receiveMessageWithCompletionHandler: handler.
/// When it's called, the block appends `value` to `calls`. Don't keep `handler` after `body` returns: the block is gone
+ (void)passReceiveHandlerCapturing:(NSInteger)value
                              calls:(NSMutableArray<NSNumber *> *)calls
                                 to:(NS_NOESCAPE void (^)(void *handler))body;

/// Same with `^(NSError *error)`, the shape of the sendMessage:completionHandler: and sendPingWithPongReceiveHandler: handlers
+ (void)passCompletionHandlerCapturing:(NSInteger)value
                                 calls:(NSMutableArray<NSNumber *> *)calls
                                    to:(NS_NOESCAPE void (^)(void *handler))body;

/// Overwrite the stack below the caller, where the stack blocks of the methods above were
+ (void)overwriteStack;

/// Receive `count` messages with -[NSURLSessionWebSocketTask receiveMessageWithCompletionHandler:], one after another,
/// passing a block literal each time, like Objective-C apps do. Then call `completion` with the messages (NSString or NSData) or the error
+ (void)receiveMessages:(NSInteger)count
                   task:(NSURLSessionWebSocketTask *)task
             completion:(void (^)(NSArray *messages, NSError *_Nullable error))completion API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));

@end

NS_ASSUME_NONNULL_END
