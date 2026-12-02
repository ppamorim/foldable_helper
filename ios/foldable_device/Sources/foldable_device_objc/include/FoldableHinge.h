#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A reserved region (fold or camera) in the queried view's coordinates.
@interface FDReservedRegion : NSObject
@property (nonatomic, readonly) CGRect frame;
@property (nonatomic, readonly) BOOL isActive;
@end

/// Hinge and reserved-region access that Swift can see on any SDK. The real
/// calls exist only when built with the iOS 27.1+ SDK; otherwise (or below
/// iOS 27.1 at runtime) every method reports no hinge.
@interface FDHingeSupport : NSObject

/// Adds a hinge interaction to `view`. `handler` gets the posture
/// ("folded", "halfOpened", "unfolded") and the angle in degrees, or a nil
/// state when the device has no hinge. Returns nil when hinge support is unavailable.
+ (nullable id<UIInteraction>)addHingeInteractionToView:(UIView *)view
                                                handler:(void (^)(NSString *_Nullable state, CGFloat degrees))handler;

/// Fold regions, inactive ones included. Read inside updateConstraints() so
/// UIKit re-runs it when they change.
+ (NSArray<FDReservedRegion *> *)divisionsInView:(UIView *)view;

/// Regions covering content (e.g. the inner camera), inactive ones included.
+ (NSArray<FDReservedRegion *> *)occlusionsInView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
