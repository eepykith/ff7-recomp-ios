#import <UIKit/UIKit.h>

/* CAMetalLayer host. bgfx will take this layer via ff7_platform_window().
 * Until FFNx is linked, the view clears the drawable itself. */
@interface FF7MetalView : UIView
/* Screen reflection: a blurred, mirrored copy of the picture just below it
 * (a 1/8-size copy of the frame, about 30 times a second; see FF7MetalView.mm) */
@property(nonatomic) BOOL reflection;
/* Screen glow: above 1, a blurred, dimmed copy of the picture fills the bars
 * around it (scaled this much about the picture's centre). 0 or 1 is off.
 * Either way the game's own layer stays opaque. */
@property(nonatomic) CGFloat glowScale;
@end
