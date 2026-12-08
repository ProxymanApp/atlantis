#import "StackBlocks.h"

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0))
@interface StackBlocksReceiver : NSObject
@property (nonatomic, strong) NSURLSessionWebSocketTask *task;
@property (nonatomic, assign) NSInteger count;
@property (nonatomic, strong) NSMutableArray *messages;
@property (nonatomic, copy, nullable) void (^completion)(NSArray *messages, NSError *_Nullable error);
@end

@implementation StackBlocksReceiver

- (void)receive
{
    // A block literal, as an argument: it's on the stack of this method
    [self.task receiveMessageWithCompletionHandler:^(NSURLSessionWebSocketMessage *_Nullable message, NSError *_Nullable error) {
        if (message == nil) {
            [self finishWithError:error];
            return;
        }
        [self.messages addObject:message.type == NSURLSessionWebSocketMessageTypeString ? message.string : message.data];
        if ((NSInteger)self.messages.count < self.count) {
            [self receive];
        } else {
            [self finishWithError:nil];
        }
    }];
}

- (void)finishWithError:(nullable NSError *)error
{
    void (^completion)(NSArray *, NSError *) = self.completion;
    self.completion = nil;
    if (completion) {
        completion([self.messages copy], error);
    }
}

@end

@implementation StackBlocks

+ (void)passReceiveHandlerCapturing:(NSInteger)value
                              calls:(NSMutableArray<NSNumber *> *)calls
                                 to:(NS_NOESCAPE void (^)(void *handler))body
{
    // __bridge doesn't copy the literal, `body` gets the stack block
    body((__bridge void *)^(id _Nullable message, NSError *_Nullable error) {
        [calls addObject:@(value)];
    });
}

+ (void)passCompletionHandlerCapturing:(NSInteger)value
                                 calls:(NSMutableArray<NSNumber *> *)calls
                                    to:(NS_NOESCAPE void (^)(void *handler))body
{
    body((__bridge void *)^(NSError *_Nullable error) {
        [calls addObject:@(value)];
    });
}

+ (void)overwriteStack
{
    volatile unsigned char bytes[64 * 1024];
    for (size_t i = 0; i < sizeof(bytes); i++) {
        bytes[i] = 0xA5;
    }
}

+ (void)receiveMessages:(NSInteger)count
                   task:(NSURLSessionWebSocketTask *)task
             completion:(void (^)(NSArray *messages, NSError *_Nullable error))completion
{
    StackBlocksReceiver *receiver = [StackBlocksReceiver new];
    receiver.task = task;
    receiver.count = count;
    receiver.messages = [NSMutableArray array];
    receiver.completion = completion;
    [receiver receive];
}

@end
