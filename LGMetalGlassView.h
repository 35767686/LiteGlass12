#import <UIKit/UIKit.h>
#import <QuartzCore/CAMetalLayer.h>

// Gercek Liquid Glass: bir CAMetalLayer, LGEngine tarafindan cizilir.
@interface LGMetalGlassView : UIView
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) BOOL homeSurface;   // dock/klasor: uygulama aciksa cizme
@property (nonatomic, assign) BOOL dirty;
@property (nonatomic, assign) CGFloat strength;   // kirilma ve parlama carpani
@property (nonatomic, assign) CGRect lastRect;
@property (nonatomic, readonly) CAMetalLayer *metalLayer;
- (void)markDirty;
@end
