#import <UIKit/UIKit.h>

/* CAMetalLayer host. bgfx will take this layer via ff7_platform_window().
 * Until FFNx is linked, the view clears the drawable itself. */
@interface FF7MetalView : UIView
/* iPhone Duo upright: draw a mirrored copy of the picture below it */
@property(nonatomic) BOOL reflection;
/* Screen glow: above 1, an enlarged copy of the picture fills the bars around
 * it (scaled this much about the picture's centre). 0 or 1 is off. */
@property(nonatomic) CGFloat glowScale;
@end
