#import <UIKit/UIKit.h>

@interface IGFeedItem : NSObject
-(BOOL)isSponsored;
-(BOOL)isSponsoredApp;
@end

@interface IGMedia : NSObject
-(NSInteger)explorePostInFeed;
-(BOOL)isOrganicMedia;
@end

BOOL isSponsored(id obj) {
	if ([obj isKindOfClass:%c(IGAdItem)]) return YES;
	if (![obj isKindOfClass:%c(IGFeedItem)]) return NO;

	return ([obj respondsToSelector:@selector(isSponsored)] && [(IGFeedItem *)obj isSponsored]) ||
		   ([obj respondsToSelector:@selector(isSponsoredApp)] && [(IGFeedItem *)obj isSponsoredApp]);
}

BOOL isSuggested(id obj) {
	if (![obj isKindOfClass:%c(IGMedia)]) return NO;

	return ([obj respondsToSelector:@selector(explorePostInFeed)] && [(IGMedia *)obj explorePostInFeed] == 1) &&
		   ([obj respondsToSelector:@selector(isOrganicMedia)] && ![(IGMedia *)obj isOrganicMedia]);
}

static NSArray *removeAdsFromList(NSArray *list) {
	NSMutableArray *filteredList = [list mutableCopy];

	[filteredList removeObjectsAtIndexes:[filteredList indexesOfObjectsPassingTest:^BOOL(id obj, NSUInteger idx, BOOL *stop) {
		return isSponsored(obj) || isSuggested(obj);
	}]];

	return filteredList;
}

%hook IGMainFeedListAdapterDataSource
-(id)objectsForListAdapter:(id)arg1 {
	return removeAdsFromList(%orig);
}
%end

%hook IGStoryAdsResponseParser
-(id)parsedObjectFromResponse:(id)arg1 {
	return nil;
}
%end

%hook IGSundialAdsResponseParser
-(id)parsedObjectFromResponse:(id)arg1 {
	return nil;
}
%end

%hook IGFeedItemChain
-(id)allChainItems {
	return nil;
}
%end

%hook IGDiscoveryGridAdNoCTAOverlayView
-(void)configureWithAdItem:(id)arg1 overlayViewStyle:(NSInteger)arg2 ctaEnabled:(BOOL)arg3 delegate:(id)arg4 surfaceType:(NSUInteger)arg5 analyticsModule:(id)arg6 labelAlignment:(NSUInteger)arg7 {
	[(UIView *)self removeFromSuperview];
}
%end

__attribute__((constructor)) static void init(void) {
	[[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(id n) {
		%init;
	}];
}
