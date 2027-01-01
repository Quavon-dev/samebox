#import "BloodApp.h"
#import "BloodViewController.h"

@interface UIView (Blood)
- (BOOL)send:(uint32_t)kind mods:(uint32_t)mods a:(int32_t)a b:(int32_t)b text:(NSData *)text;
@end
