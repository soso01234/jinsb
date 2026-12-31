//
//  POApplicationHelper.m
//  PullOverPro
//
//  Created by Will Smillie on 4/8/19.
//  Rootless port (iOS 15-16): Jond-ie.
//

#import "POApplicationHelper.h"
#import "ContextInterfaces.h"
#import "POLog.h"

@interface UIImage (POPrivate)
+ (UIImage *)_applicationIconImageForBundleIdentifier:(NSString *)bundleIdentifier format:(int)format scale:(CGFloat)scale;
@end

@implementation POApplicationHelper

// Recents live on SBMainSwitcherViewController on iOS 15 and moved to
// SBMainSwitcherControllerCoordinator on iOS 16.
+(NSArray *)recentAppLayouts{
    for (NSString *name in @[@"SBMainSwitcherControllerCoordinator", @"SBMainSwitcherViewController"]) {
        Class cls = NSClassFromString(name);
        if (![cls respondsToSelector:@selector(sharedInstance)]) continue;
        id switcher = [cls sharedInstance];
        if ([switcher respondsToSelector:@selector(recentAppLayouts)]) {
            NSArray *layouts = [[switcher valueForKey:@"recentAppLayouts"] copy];
            POLog(@"recents from %@: %lu layouts", name, (unsigned long)layouts.count);
            return layouts;
        }
    }
    POLog(@"recents: no switcher class answered");
    return @[];
}

+(NSArray *)recentAppsWithCount:(int)count{
    NSMutableArray *objects = [NSMutableArray new];
    for (id layout in [self recentAppLayouts]) {
        if ((int)objects.count >= count) break;
        NSString *bundleId = nil;
        @try {
            bundleId = [[[layout valueForKey:@"allItems"] valueForKey:@"bundleIdentifier"] firstObject];
        } @catch (NSException *e) {}
        if ([bundleId isKindOfClass:[NSString class]] && ![objects containsObject:bundleId]) {
            [objects addObject:bundleId];
        }
    }
    POLog(@"recent apps: %@", objects);
    return objects;
}

+(UIImage *)imageForBundleId:(NSString *)bundleId{
    if (!bundleId) return nil;
    // format 2 = home screen icon size (60 pt)
    return [UIImage _applicationIconImageForBundleIdentifier:bundleId format:2 scale:[UIScreen mainScreen].scale];
}

static NSString *POTrackedFrontMost;
static BOOL POHasTrackedFrontMost;

void POSetFrontMostBundleId(NSString *bundleId){
    POTrackedFrontMost = [bundleId copy];
    POHasTrackedFrontMost = YES;
}

+(NSString *)frontMostBundleId{
    if (POHasTrackedFrontMost) return POTrackedFrontMost;
    UIApplication *sb = [UIApplication sharedApplication];
    if (![sb respondsToSelector:@selector(_accessibilityFrontMostApplication)]) return nil;
    id app = [sb _accessibilityFrontMostApplication];
    return [app respondsToSelector:@selector(bundleIdentifier)] ? [app bundleIdentifier] : nil;
}

// Defaults live in the "PullOverPro" entry of jinsb/Prefs.m; rl_pref returns them when a key
// has no stored value. The values used to be duplicated in a defaultSettings dict here.

// jinsb port: settings come from the app's "Tweaks" tab, not from a preference bundle.
// rl_pref("PullOverPro", key) returns the stored value, or the default declared for the key in
// the "PullOverPro" entry of jinsb/Prefs.m. The dict is rebuilt on every call (no cache): a
// change in the app is visible at the next read, and Tweak.xm's rl_pref_changed handler rebuilds
// the drawer. Keys without a jinsb setting (favorites, hideHandle) keep their default: the
// favorites picker needs AltList, which has no jinsb equivalent, so QuickSwitch uses Recent Apps.
+(NSDictionary *)settings{
    return @{
        @"enabled": @(rl_pref_bool("PullOverPro", "enabled")),
        @"hideInLandscape": @(rl_pref_bool("PullOverPro", "hideInLandscape")),
        @"favorites": @[],
        @"recentAppsCount": @(rl_pref_double("PullOverPro", "recentAppsCount")),
        @"quickswitchScale": @(rl_pref_double("PullOverPro", "quickswitchScale")),
        @"style": rl_pref_string("PullOverPro", "style") ?: @"Recent Apps",
        @"leftHanded": @(rl_pref_bool("PullOverPro", "leftHanded")),
        @"darkHandle": @(rl_pref_bool("PullOverPro", "darkHandle")),
        @"hideLabels": @(rl_pref_bool("PullOverPro", "hideLabels")),
        @"hapticFeedback": @(rl_pref_bool("PullOverPro", "hapticFeedback")),
        @"closeOnHome": @(rl_pref_bool("PullOverPro", "closeOnHome")),
        @"hideHandle": @NO,
        @"keyboardAvoiding": @(rl_pref_bool("PullOverPro", "keyboardAvoiding")),
        @"externalKeyboard": @(rl_pref_bool("PullOverPro", "externalKeyboard")),
        @"autoNub": @(rl_pref_bool("PullOverPro", "autoNub")),
        @"autoNub-time": @(rl_pref_double("PullOverPro", "autoNub-time")),
    };
}

+(void)reloadSettings{
    // jinsb port: settings() reads rl_pref on every call, so there is nothing to invalidate.
}

+(NSUserDefaults *)state{
    static NSUserDefaults *state;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ state = [[NSUserDefaults alloc] initWithSuiteName:POStateDomain]; });
    return state;
}

@end
