// iOS's thermal state for Performance stats (src/platform/ff7_platform.c): 0 nominal, 1 fair,
// 2 serious, 3 critical. At serious and above iOS slows the processor and graphics.
#import <Foundation/Foundation.h>

int ff7_platform_thermal_state(void) {
  return (int)[NSProcessInfo processInfo].thermalState;
}
