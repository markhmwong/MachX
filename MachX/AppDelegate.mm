//
//  AppDelegate.mm
//  MachX
//
//  Created by Mark Wong on 14/12/12.
//  Copyright Whizbang 2012. All rights reserved.
//

#import "cocos2d.h"
#import <objc/runtime.h>
#import <objc/message.h>

#import "AppDelegate.h"
#if DEBUG
#import "MainScreen.h"
#import "Game.h"
#import "EndGame.h"
#endif

@implementation AppController

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
	// The window and director are created in SceneDelegate once the scene connects.
    [SDCloudUserDefaults registerForNotifications];

	return YES;
}

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options
{
	UISceneConfiguration *config = [UISceneConfiguration configurationWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
	config.delegateClass = [SceneDelegate class];
	return config;
}

// application will be killed
- (void)applicationWillTerminate:(UIApplication *)application
{

	CC_DIRECTOR_END();
}

// purge memory
- (void)applicationDidReceiveMemoryWarning:(UIApplication *)application
{
	[[CCDirector sharedDirector] purgeCachedData];
}

// next delta time will be zero
-(void) applicationSignificantTimeChange:(UIApplication *)application
{
	[[CCDirector sharedDirector] setNextDeltaTimeZero:YES];
}

@end

#if DEBUG
// Reaches any screen without tapping, for UI audits and soak tests:
//   -uiAuditScreen menu|settings|stats|menuStore|menuDisclaimer|game|pause|pauseTwice|missilePause|endGame|endStore|endStoreTwice
//   -uiAuditCredits N, -uiAuditHiScore N, -uiAuditSlots "1 6"   seed the save (slots use the store's item numbers)
//   -uiAuditLoop YES   steers at random and restarts every finished run
//   -uiAuditLoopPause YES   with -uiAuditLoop: pauses each game at 8 s, then taps Resume (and pauses again at 14 s) or Restart, alternating
//   -uiAuditLoopMenu YES   with -uiAuditLoop: every other finished run goes back to the main menu and starts again from there
//   -uiAuditTaps "4:70:50 6:250:300:60:300"   taps (seconds:x:y) and swipes (seconds:x:y:x2:y2) in cocos points, origin bottom left, through the touch dispatcher
//   -uiAuditEndRun "distance credits obstacles powerups"   a finished run for the end screen routes
//   -uiAuditDismiss N   dismisses whatever the director presents (an alert, a sheet) after N seconds and logs the director state
//   -uiAuditSignIn YES   hands the Game Center handler a sheet at 3 s and dismisses it at 7 s
//   -uiAuditTotals YES   logs the lifetime totals at launch and every 2 s
//   -uiAuditCountScenes YES   logs every replaceScene:
//   -uiAuditExit N   quits after N seconds (relaunch checks)
//   -uiAuditEvent N   holds the game on event N (3 laser, 5 missile, laser and darkened walls with red flashing, 6 missile and darkened walls, 7 laser and darkened walls)
//   -uiAuditMach N   starts the game at Mach N (more laser beams above 6)
//   -uiAuditGod YES   keeps the shield full, for screenshots
// A touch with a fixed location, enough for the cocos2d dispatcher.
@interface UIAuditTouch : UITouch
@property (nonatomic) CGPoint point;
@end

@implementation UIAuditTouch
- (CGPoint)locationInView:(UIView *)view { return self.point; }
- (CGPoint)previousLocationInView:(UIView *)view { return self.point; }
- (UIView *)view { return nil; }
- (NSUInteger)tapCount { return 1; }
@end

// Counts scene changes so tap-spam checks have a number to read.
@interface CCDirector (UIAudit)
@end

@implementation CCDirector (UIAudit)
- (void)uiAuditReplaceScene:(CCScene *)scene
{
	static int count = 0;
	NSLog(@"UIAUDIT replaceScene %d %@", ++count, NSStringFromClass([scene class]));
	[self uiAuditReplaceScene:scene]; // swizzled: runs the original
}
@end

@interface UIAuditRouter : NSObject
+ (CCScene *)startScene;
@end

@implementation UIAuditRouter

+ (id)layerOfClass:(Class)cls
{
	for (CCNode *child in [CCDirector sharedDirector].runningScene.children)
		if ([child isKindOfClass:cls])
			return child;
	return nil;
}

+ (void)send:(SEL)selector toLayer:(Class)cls after:(NSTimeInterval)delay
{
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
		[[self layerOfClass:cls] performSelector:selector withObject:nil];
	});
}

+ (void)touchPhase:(int)phase of:(UIAuditTouch *)touch at:(CGPoint)glPoint
{
	touch.point = CGPointMake(glPoint.x, [CCDirector sharedDirector].winSize.height - glPoint.y);
	NSSet *touches = [NSSet setWithObject:touch];
	CCTouchDispatcher *dispatcher = [CCDirector sharedDirector].touchDispatcher;
	if (phase == 0)
		[dispatcher touchesBegan:touches withEvent:nil];
	else if (phase == 1)
		[dispatcher touchesMoved:touches withEvent:nil];
	else
		[dispatcher touchesEnded:touches withEvent:nil];
}

// A tap, or a swipe when an end point is given.
+ (void)tapAt:(CGPoint)from to:(CGPoint)to
{
	CGSize size = [CCDirector sharedDirector].winSize;
	NSLog(@"UIAUDIT tap %.0f,%.0f to %.0f,%.0f in %.0fx%.0f", from.x, from.y, to.x, to.y, size.width, size.height);
	UIAuditTouch *touch = [[[UIAuditTouch alloc] init] autorelease];
	[self touchPhase:0 of:touch at:from];
	if (!CGPointEqualToPoint(from, to)) {
		for (int i = 1; i <= 4; i++)
			[self touchPhase:1 of:touch at:CGPointMake(from.x + (to.x - from.x) * i / 4, from.y + (to.y - from.y) * i / 4)];
	}
	[self touchPhase:2 of:touch at:to];
}

+ (void)scheduleTaps:(NSString *)taps
{
	for (NSString *tap in [taps componentsSeparatedByString:@" "]) {
		NSArray *parts = [tap componentsSeparatedByString:@":"];
		if (parts.count != 3 && parts.count != 5)
			continue;
		CGPoint from = CGPointMake([parts[1] floatValue], [parts[2] floatValue]);
		CGPoint to = parts.count == 5 ? CGPointMake([parts[3] floatValue], [parts[4] floatValue]) : from;
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([parts[0] doubleValue] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			[self tapAt:from to:to];
		});
	}
}

+ (void)logTotals
{
	GameManager *save = [GameManager sharedGameManager];
	NSLog(@"UIAUDIT totals distance %d credits %d obstacles %d powerups %d time %d balance %d plays %d music off %d sfx off %d", (int)save.totalDistance, (int)save.totalCreditsCollected, (int)save.totalObstaclesPassed, (int)save.totalPowerupsCollected, (int)save.totalTimePlayed, (int)save.totalCredits, (int)save.playCount, save.isMusicOff, save.isSoundEffectsOff);
}

+ (void)logDirector
{
	NSLog(@"UIAUDIT director paused %d sheet %d", [CCDirector sharedDirector].isPaused, [CCDirector sharedDirector].presentedViewController != nil);
}

+ (void)loopTick
{
	static int runs = 0;
	static CGFloat tilt = 0;
	static BOOL goMenu = NO;
	static int age = 0, games = 0;
	static BOOL runPending = YES; // a run has finished and not been logged yet (not keyed on the EndGame's address, which is reused once it is freed)
	Game *game = [self layerOfClass:[Game class]];
	EndGame *end = [self layerOfClass:[EndGame class]];
	BOOL viaMenu = [[NSUserDefaults standardUserDefaults] boolForKey:@"uiAuditLoopMenu"];
	MainScreen *menu = viaMenu ? [self layerOfClass:[MainScreen class]] : nil;
	if (game) {
		runPending = YES;
		if ([[NSUserDefaults standardUserDefaults] boolForKey:@"uiAuditLoopPause"]) {
			static char seenKey;
			if (!objc_getAssociatedObject(game, &seenKey)) { // a new game (not told apart by address, which is reused once a game is freed)
				objc_setAssociatedObject(game, &seenKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
				age = 0;
				games++;
			}
			age++;
			BOOL resumes = games % 2 == 0;
			if (age == 480 || (resumes && age == 840))
				[game pause:nil];
			else if (age == 600)
				[self tapAt:resumes ? CGPointMake(93, 240) : CGPointMake(228, 240) to:resumes ? CGPointMake(93, 240) : CGPointMake(228, 240)];
			else if (resumes && age == 900)
				[self tapAt:CGPointMake(228, 240) to:CGPointMake(228, 240)];
		}
		if (arc4random() % 8 == 0)
			tilt = ((int)(arc4random() % 101) - 50) / 100.0;
		CMAcceleration a = { tilt, 0, 0 };
		[game accelerometerDidAccelerate:a];
	} else if (end) {
		// Logged once per end screen, but Retry is pressed every tick of the fade to prove extra taps are ignored.
		if (runPending) {
			runPending = NO;
			GameManager *save = [GameManager sharedGameManager];
			NSLog(@"UIAUDIT run %d distance %d credits %d obstacles %d powerups %d time %d", ++runs, (int)save.distanceTraveled, (int)save.creditsCollectedThisGame, (int)save.obstaclesPassed, (int)save.powerupsCollected, (int)save.timePlayedThisGame);
			[self logTotals];
			goMenu = viaMenu && runs % 2 == 0;
		}
		[end performSelector:goMenu ? @selector(Back) : @selector(Restart)];
	} else if (menu) {
		[menu ccTouchesEnded:nil withEvent:nil]; // starts a game (a tap anywhere does)
	}
}

// The game scene, held on an event and kept alive when asked, so screenshots can catch a laser or the walls going dark.
+ (CCScene *)gameScene
{
	NSUserDefaults *args = [NSUserDefaults standardUserDefaults];
	CCScene *scene = [Game scene];
	Game *game = nil;
	for (CCNode *child in scene.children)
		if ([child isKindOfClass:[Game class]])
			game = (Game *)child;
	if ([args objectForKey:@"uiAuditMach"])
		[game setValue:@([args integerForKey:@"uiAuditMach"]) forKey:@"_machLevel"];
	if ([args objectForKey:@"uiAuditEvent"] || [args boolForKey:@"uiAuditGod"]) {
		NSInteger event = [args integerForKey:@"uiAuditEvent"];
		BOOL god = [args boolForKey:@"uiAuditGod"];
		[NSTimer scheduledTimerWithTimeInterval:0.25 repeats:YES block:^(NSTimer *timer) {
			Game *running = [self layerOfClass:[Game class]];
			if (running == nil)
				return;
			if (event)
				[running setValue:@(event) forKey:@"_eventType"];
			if (god)
				[running.player setShieldToMax];
		}];
	}
	return scene;
}

+ (CCScene *)startScene
{
	NSUserDefaults *args = [NSUserDefaults standardUserDefaults];
	GameManager *save = [GameManager sharedGameManager];
	// Touches arrive in the view's bounds and cocos2d converts them with winSize, so the two must agree at the first scene.
	NSLog(@"UIAUDIT first scene: winSize %@, GL view bounds %@, safe top %.1f bottom %.1f", NSStringFromCGSize([CCDirector sharedDirector].winSize), NSStringFromCGRect([CCDirector sharedDirector].view.bounds), MXSafeTop(), MXSafeBottom());
	if ([args objectForKey:@"uiAuditCredits"])
		save.totalCredits = (int)[args integerForKey:@"uiAuditCredits"];
	if ([args objectForKey:@"uiAuditHiScore"])
		save.hiScore = (int)[args integerForKey:@"uiAuditHiScore"];
	NSArray *slots = [[args stringForKey:@"uiAuditSlots"] componentsSeparatedByString:@" "];
	if (slots.count == 2) {
		save.slot1 = [slots[0] intValue];
		save.slot2 = [slots[1] intValue];
		save.spaceBridge1Stock = save.spaceBridge2Stock = save.spaceBridge3Stock = 3;
		save.magnetStock = save.doubleCreditsStock = save.extraLifeStock = 3;
	}
	NSString *screen = [args stringForKey:@"uiAuditScreen"];
	if ([screen hasPrefix:@"end"]) {
		// An end screen with no run behind it would count the previous run's saved numbers again.
		NSArray *run = [[args stringForKey:@"uiAuditEndRun"] componentsSeparatedByString:@" "];
		PlayerStats *stats = [PlayerStats sharedXPManager];
		[stats setDistance:run.count == 4 ? [run[0] intValue] : 0];
		save.creditsCollectedThisGame = run.count == 4 ? [run[1] intValue] : 0;
		[stats setCredits:save.creditsCollectedThisGame];
		[stats setObstacles:run.count == 4 ? [run[2] intValue] : 0];
		[stats setPowerups:run.count == 4 ? [run[3] intValue] : 0];
		save.timePlayedThisGame = 0;
	}
	[save saveGameData];

	if ([args boolForKey:@"uiAuditCountScenes"]) {
		Method original = class_getInstanceMethod([CCDirector class], @selector(replaceScene:));
		Method counting = class_getInstanceMethod([CCDirector class], @selector(uiAuditReplaceScene:));
		method_exchangeImplementations(original, counting);
	}
	if ([args boolForKey:@"uiAuditSignIn"]) {
		// Plays the part of GameKit: hands the sign-in handler a sheet, then dismisses it without a callback (a cancel).
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			void (^handler)(UIViewController *, NSError *) = (void (^)(UIViewController *, NSError *))[GKLocalPlayer localPlayer].authenticateHandler;
			UIViewController *sheet = [[[UIViewController alloc] init] autorelease];
			sheet.view.backgroundColor = [UIColor redColor];
			NSLog(@"UIAUDIT sign-in sheet handed over");
			handler(sheet, nil);
		});
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			NSLog(@"UIAUDIT sign-in sheet dismissed");
			[[CCDirector sharedDirector] dismissViewControllerAnimated:YES completion:nil];
		});
		[NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(logDirector) userInfo:nil repeats:YES];
	}
	if ([args objectForKey:@"uiAuditDismiss"]) {
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([args doubleForKey:@"uiAuditDismiss"] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			NSLog(@"UIAUDIT dismiss: presented %d, paused %d", [CCDirector sharedDirector].presentedViewController != nil, [CCDirector sharedDirector].isPaused);
			[[CCDirector sharedDirector] dismissViewControllerAnimated:YES completion:^{
				NSLog(@"UIAUDIT dismissed: presented %d, paused %d, animating %d", [CCDirector sharedDirector].presentedViewController != nil, [CCDirector sharedDirector].isPaused, [CCDirector sharedDirector].isAnimating);
			}];
		});
		[NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(logDirector) userInfo:nil repeats:YES];
	}
	if ([args boolForKey:@"uiAuditTotals"]) {
		NSLog(@"UIAUDIT launch");
		[self logTotals];
		[NSTimer scheduledTimerWithTimeInterval:2 target:self selector:@selector(logTotals) userInfo:nil repeats:YES];
	}
	if ([args stringForKey:@"uiAuditTaps"])
		[self scheduleTaps:[args stringForKey:@"uiAuditTaps"]];
	if ([args objectForKey:@"uiAuditExit"])
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([args doubleForKey:@"uiAuditExit"] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ exit(0); });

	if ([args boolForKey:@"uiAuditLoop"])
		[NSTimer scheduledTimerWithTimeInterval:1.0 / 60 target:self selector:@selector(loopTick) userInfo:nil repeats:YES];

	if ([screen isEqualToString:@"menu"])
		return [MainScreen scene];
	if ([screen isEqualToString:@"settings"] || [screen isEqualToString:@"stats"]) {
		[self send:@selector(settings:) toLayer:[MainScreen class] after:4];
		if ([screen isEqualToString:@"stats"])
			[self send:@selector(stats:) toLayer:[MainScreen class] after:5.5];
		return [MainScreen scene];
	}
	if ([screen isEqualToString:@"menuStore"]) {
		[self send:@selector(store:) toLayer:[MainScreen class] after:4];
		return [MainScreen scene];
	}
	if ([screen isEqualToString:@"menuDisclaimer"]) {
		// The disclaimer button is commented out of the store, so the copy can only be seen from here.
		[self send:@selector(store:) toLayer:[MainScreen class] after:3];
		dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
			id layer = [self layerOfClass:[MainScreen class]];
			id store = [layer valueForKey:@"_storeMenuLayer"];
			NSLog(@"UIAUDIT disclaimer on %@ in %@", store, layer);
			[store performSelector:@selector(disclaimer:) withObject:nil];
		});
		return [MainScreen scene];
	}
	if ([screen isEqualToString:@"game"])
		return [self gameScene];
	if ([screen isEqualToString:@"pause"]) {
		[self send:@selector(pause:) toLayer:[Game class] after:5];
		return [self gameScene];
	}
	if ([screen isEqualToString:@"pauseTwice"]) {
		// pause: again after pausing must add no second set of buttons (menu children stay at 6).
		for (NSNumber *delay in @[@5, @5.5]) {
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)([delay doubleValue] * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				Game *game = [self layerOfClass:[Game class]];
				[game pause:nil];
				NSLog(@"UIAUDIT pause menu children %d, game children %d", (int)[[game valueForKey:@"_ingameMenu"] children].count, (int)game.children.count);
			});
		}
		return [Game scene];
	}
	if ([screen isEqualToString:@"missilePause"]) {
		// Fires a missile (0.7 s delay at Mach 1), pauses before it lands, and resumes later: the count must stay 0 while paused.
		void (^step)(double, void (^)(Game *)) = ^(double at, void (^block)(Game *)) {
			dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(at * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
				block([self layerOfClass:[Game class]]);
			});
		};
		void (^count)(Game *) = ^(Game *game) {
			NSLog(@"UIAUDIT missiles %d paused %d actions %d", (int)[[game valueForKey:@"_missileArray"] count], (int)[[game valueForKey:@"_isPaused"] boolValue], (int)[game numberOfRunningActions]);
		};
		// spawnMissile: isn't in Game.h, so call it with a ccTime argument by hand
		void (^spawn)(Game *) = ^(Game *game) {
			((void (*)(id, SEL, ccTime))objc_msgSend)(game, @selector(spawnMissile:), 5.0);
		};
		BOOL pauses = ![args boolForKey:@"uiAuditNoPause"]; // the control run: same shots without pausing
		step(2.5, ^(Game *game) { spawn(game); spawn(game); if (pauses) [game pause:nil]; count(game); });
		step(3.5, count);
		step(5, count);
		step(5.5, ^(Game *game) { if (pauses) [game resume:nil]; count(game); });
		for (double at = 2.6; at < 7.5; at += 0.1)
			step(at, count);
		return [Game scene];
	}
	if ([screen isEqualToString:@"endGame"])
		return [EndGame scene];
	if ([screen isEqualToString:@"endStore"]) {
		[self send:@selector(ShoppingCart) toLayer:[EndGame class] after:3];
		return [EndGame scene];
	}
	if ([screen isEqualToString:@"endStoreTwice"]) {
		[self send:@selector(ShoppingCart) toLayer:[EndGame class] after:3];
		[self send:@selector(Back) toLayer:[EndGame class] after:5];
		[self send:@selector(ShoppingCart) toLayer:[EndGame class] after:7];
		return [EndGame scene];
	}
	return [CompanyLayer scene];
}

@end
#endif

static const CGFloat kDesignWidth = 320.0f;

// The safe area in design points (the 320 wide space cocos2d lays out in), updated by every layout pass of the root view controller.
static CGFloat sSafeTop = 0;
static CGFloat sSafeBottom = 0;

CGFloat MXSafeTop(void)
{
	return sSafeTop;
}

CGFloat MXSafeBottom(void)
{
	return sSafeBottom;
}

// A y that is `offset` points below the top of the safe area.
CGFloat MXTopY(CGFloat offset)
{
	return [CCDirector sharedDirector].winSize.height - sSafeTop - offset;
}

// A y that is `fraction` of the way up the safe area.
CGFloat MXSafeY(CGFloat fraction)
{
	CGFloat height = [CCDirector sharedDirector].winSize.height - sSafeTop - sSafeBottom;
	return sSafeBottom + height * fraction;
}

@implementation MachXRootViewController
{
	CCDirectorIOS *director_;
}

- (instancetype)initWithDirector:(CCDirectorIOS *)director
{
	if ((self = [super initWithNibName:nil bundle:nil])) {
		director_ = director;
	}
	return self;
}

- (void)viewDidLoad
{
	[super viewDidLoad];
	self.view.backgroundColor = [UIColor blackColor];

	[self addChildViewController:director_];
	[self.view addSubview:director_.view];
	[director_ didMoveToParentViewController:self];
}

// Runs before the GL view lays itself out, so cocos2d only ever sees the design size, and before the
// first scene is built, so the safe area insets are known by then.
// The GL view fills the whole screen. The scene keeps its furniture inside the insets.
- (void)viewDidLayoutSubviews
{
	[super viewDidLayoutSubviews];

	CGRect bounds = self.view.bounds;
	if (CGRectIsEmpty(bounds))
		return;

	CGFloat scale = bounds.size.width / kDesignWidth;
	CGRect designBounds = CGRectMake(0, 0, kDesignWidth, ceil(bounds.size.height / scale));

	// Bottom aligned, so the rounding up of the design height (under a point) is lost off the top.
	UIEdgeInsets insets = self.view.safeAreaInsets;
	sSafeBottom = insets.bottom / scale;
	sSafeTop = insets.top / scale;
#if DEBUG
	NSLog(@"UIAUDIT layout bounds %.0fx%.0f insets top %.1f bottom %.1f design %.0fx%.0f safe top %.1f bottom %.1f", bounds.size.width, bounds.size.height, insets.top, insets.bottom, designBounds.size.width, designBounds.size.height, sSafeTop, sSafeBottom);
#endif

	UIView *glView = director_.view;
	if (!CGRectEqualToRect(glView.bounds, designBounds)) {
		glView.transform = CGAffineTransformIdentity;
		glView.bounds = designBounds;
	}
	glView.center = CGPointMake(CGRectGetMidX(bounds), CGRectGetMaxY(bounds) - designBounds.size.height * scale / 2);
	glView.transform = CGAffineTransformMakeScale(scale, scale);
}

- (BOOL)prefersStatusBarHidden
{
	return YES;
}

- (BOOL)prefersHomeIndicatorAutoHidden
{
	return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations
{
	return UIInterfaceOrientationMaskPortrait;
}

@end

@implementation SceneDelegate

@synthesize window=window_, rootViewController=rootViewController_, director=director_;

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions
{
	if (![scene isKindOfClass:[UIWindowScene class]])
		return;

	// Create the main window
	window_ = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
	window_.backgroundColor = [UIColor blackColor];


	// Create an CCGLView with a RGB565 color buffer, and a depth buffer of 0-bits
	CCGLView *glView = [CCGLView viewWithFrame:[window_ bounds]
								   pixelFormat:kEAGLColorFormatRGB565	//kEAGLColorFormatRGBA8
								   depthFormat:0	//GL_DEPTH_COMPONENT24_OES
							preserveBackbuffer:NO
									sharegroup:nil
								 multiSampling:NO
							   numberOfSamples:0];

	// Enable multiple touches
	[glView setMultipleTouchEnabled:YES];

	director_ = (CCDirectorIOS*) [CCDirector sharedDirector];

	// Display FSP and SPF
	[director_ setDisplayStats:NO];

	// set FPS at 60
	[director_ setAnimationInterval:1.0/60];

	// attach the openglView to the director
	[director_ setView:glView];

	// for rotation and other messages
	[director_ setDelegate:self];

	// 2D projection
	[director_ setProjection:kCCDirectorProjection2D];
	//	[director setProjection:kCCDirectorProjection3D];

	// Enables High Res mode (Retina Display) on iPhone 4 and maintains low res on all other devices
	if( ! [director_ enableRetinaDisplay:YES] )
		CCLOG(@"Retina Display Not supported");

	// Default texture format for PNG/BMP/TIFF/JPEG/GIF images
	// It can be RGBA8888, RGBA4444, RGB5_A1, RGB565
	// You can change anytime.
	[CCTexture2D setDefaultAlphaPixelFormat:kCCTexture2DPixelFormat_RGBA8888];

	// If the 1st suffix is not found and if fallback is enabled then fallback suffixes are going to searched. If none is found, it will try with the name without suffix.
	// On iPad HD  : "-ipadhd", "-ipad",  "-hd"
	// On iPad     : "-ipad", "-hd"
	// On iPhone HD: "-hd"
	CCFileUtils *sharedFileUtils = [CCFileUtils sharedFileUtils];
	[sharedFileUtils setEnableFallbackSuffixes:NO];				// Default: NO. No fallback suffixes are going to be used
	[sharedFileUtils setiPhoneRetinaDisplaySuffix:@"-hd"];		// Default on iPhone RetinaDisplay is "-hd"
	[sharedFileUtils setiPadSuffix:@"-ipad"];					// Default on iPad is "ipad"
	[sharedFileUtils setiPadRetinaDisplaySuffix:@"-ipadhd"];	// Default on iPad RetinaDisplay is "-ipadhd"

	// Assume that PVR images have premultiplied alpha
	[CCTexture2D PVRImagesHavePremultipliedAlpha:YES];

	// Host the Director in a root view controller that scales it to the screen
	rootViewController_ = [[MachXRootViewController alloc] initWithDirector:director_];

	// set it as the root view controller
	[window_ setRootViewController:rootViewController_];

	// make main window visible
	[window_ makeKeyAndVisible];
}

// This is needed for iOS4 and iOS5 in order to ensure
// that the 1st scene has the correct dimensions
// This is not needed on iOS6 and could be added to the application:didFinish...
-(void) directorDidReshapeProjection:(CCDirector*)director
{
	if(director.runningScene == nil) {
		// Add the first scene to the stack. The director will draw it immediately into the framebuffer. (Animation is started automatically when the view is displayed.)
		// and add the scene to the stack. The director will run it when it automatically when the view is displayed.
#if DEBUG
		[director runWithScene:[UIAuditRouter startScene]];
#else
		[director runWithScene:[CompanyLayer scene]];
#endif
	}
}

// getting a call, pause the game
- (void)sceneWillResignActive:(UIScene *)scene
{
	if( director_.presentedViewController == nil )
		[director_ pause];
}

// call got rejected
- (void)sceneDidBecomeActive:(UIScene *)scene
{
	if( director_.presentedViewController == nil )
		[director_ resume];
}

- (void)sceneDidEnterBackground:(UIScene *)scene
{
	if( director_.presentedViewController == nil )
		[director_ stopAnimation];
}

- (void)sceneWillEnterForeground:(UIScene *)scene
{
	if( director_.presentedViewController == nil )
		[director_ startAnimation];
}

@end
