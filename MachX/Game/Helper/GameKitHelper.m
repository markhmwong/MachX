#import "GameKitHelper.h"
//#import "GameConstants.h"

@interface GameKitHelper () {
    BOOL _gameCenterFeaturesEnabled;
    BOOL _authenticationStarted;
    BOOL _pausedForSignIn;
}
@end

@implementation GameKitHelper

#pragma mark Singleton stuff

+(id) sharedGameKitHelper {
    static GameKitHelper *sharedGameKitHelper;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedGameKitHelper =
        [[GameKitHelper alloc] init];
    });
    return sharedGameKitHelper;
}

#pragma mark Player Authentication

-(void) authenticateLocalPlayer {
    // The handler stays registered for the life of the app, so once per launch is enough.
    if (_authenticationStarted)
        return;
    _authenticationStarted = YES;
    
    __weak GKLocalPlayer* localPlayer =
    [GKLocalPlayer localPlayer];
    
    localPlayer.authenticateHandler =
    ^(UIViewController *viewController,
      NSError *error) {
        
        [self setLastError:error];
        
        if (localPlayer.authenticated) {
            _gameCenterFeaturesEnabled = YES;
            [self resumeAfterSignIn];
        } else if(viewController) {
            _gameCenterFeaturesEnabled = NO;
            // Only resume what this pause started, and don't count on GameKit calling back when
            // the sheet is cancelled.
            if (![CCDirector sharedDirector].isPaused) {
                [[CCDirector sharedDirector] pause];
                _pausedForSignIn = YES;
            }
            [self presentViewController:viewController];
            [self resumeWhenSheetIsGone];
        } else {
            _gameCenterFeaturesEnabled = NO;
            [self resumeAfterSignIn];
        }
    };
}

-(void) resumeAfterSignIn {
    if (_pausedForSignIn) {
        _pausedForSignIn = NO;
        [[CCDirector sharedDirector] resume];
    }
}

-(void) resumeWhenSheetIsGone {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (!_pausedForSignIn)
            return;
        if ([CCDirector sharedDirector].presentedViewController)
            [self resumeWhenSheetIsGone];
        else
            [self resumeAfterSignIn];
    });
}

#pragma mark Property setters

-(void) setLastError:(NSError*)error {
    NSError *previous = _lastError;
    _lastError = [error copy];
    [previous release];
    if (_lastError) {
        NSLog(@"GameKitHelper ERROR: %@", [[_lastError userInfo]
                                           description]);
    }
}

#pragma mark UIViewController stuff

-(UIViewController*) getRootViewController {
    // keyWindow is unreliable under the scene life cycle; the director is always on screen.
    return [CCDirector sharedDirector];
}

-(void)presentViewController:(UIViewController*)vc {
    UIViewController* rootVC = [self getRootViewController];
    [rootVC presentViewController:vc animated:YES
                       completion:nil];
}

-(void) submitScore:(int64_t)score
           category:(NSString*)category {
    //1: Check if Game Center
    //   features are enabled
    if (!_gameCenterFeaturesEnabled) {
        CCLOG(@"Player not authenticated");
        return;
    }
    
    //2: Send the score to Game Center
    [GKLeaderboard submitScore:(NSInteger)score
                       context:0
                        player:[GKLocalPlayer localPlayer]
                leaderboardIDs:@[category]
             completionHandler:^(NSError* error) {
         
         [self setLastError:error];
         
         BOOL success = (error == nil);
         
         if ([_delegate
              respondsToSelector:
              @selector(onScoresSubmitted:)]) {
             
             [_delegate onScoresSubmitted:success];
         }
     }];
}
@end