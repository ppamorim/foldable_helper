#import "FoldableHinge.h"

@implementation FDReservedRegion
- (instancetype)initWithFrame:(CGRect)frame active:(BOOL)active {
  if ((self = [super init])) {
    _frame = frame;
    _isActive = active;
  }
  return self;
}
@end

// Gate on the SDK being compiled against: these symbols do not exist in
// older SDKs, so a runtime @available check alone does not compile there.
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 270100

/// Same values as the Android getStateFromAngle; the angle thresholds are
/// only the fallback for an unknown status.
static NSString *FDState(UIHingeStatus status, CGFloat degrees) API_AVAILABLE(ios(27.1)) {
  switch (status) {
    case UIHingeStatusClosed: return @"folded";
    case UIHingeStatusFullyOpen: return @"unfolded";
    case UIHingeStatusPartiallyOpen: return @"halfOpened";
    default: return degrees <= 0 ? @"folded" : degrees >= 175 ? @"unfolded" : @"halfOpened";
  }
}

static NSArray<FDReservedRegion *> *FDRegions(UIView *view, UIViewReservedRegionKind *kind) API_AVAILABLE(ios(27.1)) {
  NSMutableArray<FDReservedRegion *> *result = [NSMutableArray array];
  for (UIViewReservedRegion *region in [view reservedRegionsOfKind:kind
                                                           options:UIViewReservedRegionQueryOptionsIncludeInactive]) {
    [result addObject:[[FDReservedRegion alloc] initWithFrame:region.frame active:region.isActive]];
  }
  return result;
}

@implementation FDHingeSupport

+ (id<UIInteraction>)addHingeInteractionToView:(UIView *)view
                                       handler:(void (^)(NSString *, CGFloat))handler {
  if (@available(iOS 27.1, *)) {
    // Called with the initial state, then on every hinge change; `hinge` is
    // nil on devices without one.
    UIHingeInteraction *interaction = [[UIHingeInteraction alloc]
        initWithUpdateHandler:^(UIHingeInteraction *_, UIHingeInteractionUpdate *update) {
          UIHinge *hinge = update.hinge;
          if (hinge == nil) {
            handler(nil, 0);
            return;
          }
          CGFloat degrees = hinge.angle * 180.0 / M_PI;
          handler(FDState(hinge.status, degrees), degrees);
        }];
    [view addInteraction:interaction];
    return interaction;
  }
  return nil;
}

+ (NSArray<FDReservedRegion *> *)divisionsInView:(UIView *)view {
  if (@available(iOS 27.1, *)) return FDRegions(view, UIViewReservedRegionKind.divisionRegionKind);
  return @[];
}

+ (NSArray<FDReservedRegion *> *)occlusionsInView:(UIView *)view {
  if (@available(iOS 27.1, *)) return FDRegions(view, UIViewReservedRegionKind.occlusionRegionKind);
  return @[];
}

@end

#else

@implementation FDHingeSupport

+ (id<UIInteraction>)addHingeInteractionToView:(UIView *)view
                                       handler:(void (^)(NSString *, CGFloat))handler {
  return nil;
}

+ (NSArray<FDReservedRegion *> *)divisionsInView:(UIView *)view {
  return @[];
}

+ (NSArray<FDReservedRegion *> *)occlusionsInView:(UIView *)view {
  return @[];
}

@end

#endif
