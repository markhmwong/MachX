//
//  IntroLayer.m
//  CrazyPlanes_cc2
//
//  Created by Mark Wong on 23/09/12.
//  Copyright Mark Wong 2012. All rights reserved.
//


// Import the interfaces
#import "MainScreen.h"
#include <sys/utsname.h>

#define font "Walkway Bold"

#pragma mark - IntroLayer

// HelloWorldLayer implementation
@implementation MainScreen

// The buttons run first and the borders after them: settings() and back() fade each range by tag.
typedef enum menuButtons {
    kSettingsButton = 0,
    kFacebookButton = 1,
    kBackButton = 2,
    kBackBorder = 3,
    kFacebookBorder = 4,
    kSettingsBorder = 5,
    kStatsNameLabel = 6
} menuButtons;

// A border's fade is tagged (its rotation runs for ever, so stopAllActions is out) so the next fade can cancel one still running or waiting.
static const int kBorderFadeTag = 99;

@synthesize parallax = _parallax;

+(CCScene *) scene
{
	// 'scene' is an autorelease object.
	CCScene *scene = [CCScene node];
	
	// 'layer' is an autorelease object.
	MainScreen *layer = [[[MainScreen alloc] init] autorelease];
	
	// add layer as a child to scene
	[scene addChild: layer];
	
	// return the scene
	return scene;
}

//
-(id) init
{
	if ((self=[super init])) {
        // The helper ignores every call after the first, so this signs in once per launch.
        [[GameKitHelper sharedGameKitHelper] authenticateLocalPlayer];
        [[GameManager sharedGameManager] loadGameData];

        _winSize = [CCDirector sharedDirector].winSize;

        self.isTouchEnabled = TRUE;
        _canStartGame = TRUE;
        
        _background = [CCLayerColor layerWithColor:ccc4(80, 100, 200, 255)];
        [self addChild:_background z:-10];
        _background2 = [CCLayerColor layerWithColor:ccc4(80, 100, 200, 255)];
        [self addChild:_background2 z:-9];
        
        [_background runAction:[CCRepeatForever actionWithAction:[CCSequence actions:[CCDelayTime actionWithDuration:15], [CCTintTo actionWithDuration:20 red:40 green:60 blue:135], [CCDelayTime actionWithDuration:15], [CCTintTo actionWithDuration:15 red:30 green:40 blue:80], nil]]];
        
        _titleLayer = [[CCLayer alloc] init];
        [self addChild:_titleLayer z:1];
        
        _settingsLayer = [[CCLayer alloc] init];
        _settingsLayer.position = ccp(320, 0);
        [self addChild:_settingsLayer z:1];
        
        _statsLayer = [[CCLayer alloc] init];
        _statsLayer.position = ccp(_settingsLayer.position.x, 0);
        [self addChild:_statsLayer z:1];
        
        _shootingStarsLayer = [[ShootingStars alloc] init];
        [self addChild:_shootingStarsLayer z:-3];
        
        [self performSelector:@selector(introScene) withObject:self afterDelay:1];
        //[self introScene];
        [self parallaxBG];
        [self schedule:@selector(update:)];
        [self settingsLayer];
        [self playCount];
        [self menu];
        [self BGMCheck];
        [self SFXCheck];
        //[self printiCloudDictionary];
        //[[SimpleAudioEngine sharedEngine] playBackgroundMusic:@"MainMenu.mp3" loop:TRUE];
        [[SimpleAudioEngine sharedEngine] playBackgroundMusic:@"mainMenuAmbience.m4a" loop:TRUE];
	}
	return self;
}

- (void) playCount {
    //int playCount = 0;//grab from database/iCloud
    //NSString *playCountStr = [NSString stringWithFormat:@"Play Count: %d", playCount];
    //int playCount = [SDCloudUserDefaults]
    _playCountLabel = [CCLabelTTF labelWithString:[NSString stringWithFormat:@"Play Count: %d", [GameManager sharedGameManager].playCount] fontName:@font fontSize:14 dimensions:CGSizeMake(300, 30) hAlignment:kCCTextAlignmentCenter];
    // Text sits at the top of its box, so this puts it a little above the safe bottom and clear of the buttons.
    _playCountLabel.position = ccp(160, MXSafeBottom() + 16);
    [self addChild:_playCountLabel];
}

- (void) facebookButton {
    NSURL *url = [NSURL URLWithString:@"http://www.facebook.com/106361042867903"];
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
}

- (void) introScene {
    _speed = -12;
    
    CCSprite *title = [CCSprite spriteWithFile:@"title-hd.png"];
    title.position = ccp(160, _winSize.height * 0.80);
    //[self addChild:title];
    
    CCSprite *title_fill = [CCSprite spriteWithFile:@"title_fill-hd.png"];
    title_fill.position = ccp(130, _winSize.height * 0.83);
    title_fill.opacity = 0;
    //[self addChild:title_fill];
    CCSprite *title_outline = [CCSprite spriteWithFile:@"title_outline-hd.png"];
    title_outline.position = ccp(130, _winSize.height * 0.83);
    title_outline.opacity = 0;
    //[self addChild:title_outline];
    
    [title_outline runAction:[CCRepeatForever actionWithAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.2], [CCFadeTo actionWithDuration:0.2 opacity:200], [CCFadeTo actionWithDuration:0.2 opacity:255], nil]]];
    [title_fill runAction:[CCSequence actions:[CCFadeIn actionWithDuration:0.2], [CCDelayTime actionWithDuration:0.2f], [CCFadeTo actionWithDuration:0.3 opacity:20], nil]];
    
    CCSprite *titleM_outline = [CCSprite spriteWithFile:@"titleM_outline-hd.png"];
    titleM_outline.position = ccp(48, MXSafeY(0.81));
    titleM_outline.opacity = 0;
    [_titleLayer addChild:titleM_outline];
    
    CCSprite *titleA_outline = [CCSprite spriteWithFile:@"titleA_outline-hd.png"];
    titleA_outline.position = ccp(83, MXSafeY(0.81));
    titleA_outline.opacity = 0;
    [_titleLayer addChild:titleA_outline];
    
    CCSprite *titleC_outline = [CCSprite spriteWithFile:@"titleC_outline-hd.png"];
    titleC_outline.position = ccp(123, MXSafeY(0.81));
    titleC_outline.opacity = 0;
    [_titleLayer addChild:titleC_outline];
    
    CCSprite *titleH_outline = [CCSprite spriteWithFile:@"titleH_outline-hd.png"];
    titleH_outline.position = ccp(153, MXSafeY(0.81));
    titleH_outline.opacity = 0;
    [_titleLayer addChild:titleH_outline];
    
    CCSprite *titleM_fill = [CCSprite spriteWithFile:@"titleM_fill-hd.png"];
    titleM_fill.position = ccp(58, MXSafeY(0.81));
    titleM_fill.opacity = 0;
    [_titleLayer addChild:titleM_fill];
    
    CCSprite *titleA_fill = [CCSprite spriteWithFile:@"titleA_fill-hd.png"];
    titleA_fill.position = ccp(93, MXSafeY(0.81));
    titleA_fill.opacity = 0;
    [_titleLayer addChild:titleA_fill];
    
    CCSprite *titleC_fill = [CCSprite spriteWithFile:@"titleC_fill-hd.png"];
    titleC_fill.position = ccp(133, MXSafeY(0.81));
    titleC_fill.opacity = 0;
    [_titleLayer addChild:titleC_fill];
    
    CCSprite *titleH_fill = [CCSprite spriteWithFile:@"titleH_fill-hd.png"];
    titleH_fill.position = ccp(163, MXSafeY(0.81));
    titleH_fill.opacity = 0;
    [_titleLayer addChild:titleH_fill];
    
    [titleM_outline runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.25], [CCSpawn actions:[CCFadeTo actionWithDuration:0.2 opacity:255], [CCMoveTo actionWithDuration:0.2 position:ccp(58, MXSafeY(0.81))], nil], nil]];
    [titleA_outline runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.45], [CCSpawn actions:[CCFadeTo actionWithDuration:0.2 opacity:255], [CCMoveTo actionWithDuration:0.2 position:ccp(93, MXSafeY(0.81))], nil], nil]];
    [titleC_outline runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.65], [CCSpawn actions:[CCFadeTo actionWithDuration:0.2 opacity:255], [CCMoveTo actionWithDuration:0.2 position:ccp(133, MXSafeY(0.81))], nil], nil]];
    [titleH_outline runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.85], [CCSpawn actions:[CCFadeTo actionWithDuration:0.2 opacity:255], [CCMoveTo actionWithDuration:0.2 position:ccp(163, MXSafeY(0.81))], nil], nil]];
    
    [titleM_fill runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.25], [CCFadeIn actionWithDuration:0.25], [CCDelayTime actionWithDuration:0.4], [CCFadeTo actionWithDuration:0.25 opacity:50], nil]];
    [titleA_fill runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.25], [CCFadeIn actionWithDuration:0.25], [CCDelayTime actionWithDuration:0.4], [CCFadeTo actionWithDuration:0.25 opacity:50], nil]];
    [titleC_fill runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.25], [CCFadeIn actionWithDuration:0.25], [CCDelayTime actionWithDuration:0.4], [CCFadeTo actionWithDuration:0.25 opacity:50], nil]];
    [titleH_fill runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.25], [CCFadeIn actionWithDuration:0.25], [CCDelayTime actionWithDuration:0.4], [CCFadeTo actionWithDuration:0.25 opacity:50], nil]];
    
    CCSprite *titleX_outline = [CCSprite spriteWithFile:@"titleX_outline-hd.png"];
    titleX_outline.position = ccp(218, MXSafeY(0.83));
    titleX_outline.opacity = 0;
    [_titleLayer addChild:titleX_outline];
    
    CCSprite *titleX_fill = [CCSprite spriteWithFile:@"titleX_fill-hd.png"];
    titleX_fill.position = ccp(233, MXSafeY(0.83));
    titleX_fill.opacity = 0;
    [_titleLayer addChild:titleX_fill];
    
    [titleX_outline runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.05], [CCMoveTo actionWithDuration:0.2 position:ccp(233, MXSafeY(0.83))], nil]];
    
    [titleX_outline runAction:[CCRepeatForever actionWithAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.1], [CCFadeTo actionWithDuration:0.2 opacity:150], [CCFadeTo actionWithDuration:0.2 opacity:255], nil]]];
    [titleX_fill runAction:[CCSequence actions:[CCDelayTime actionWithDuration:1.25], [CCFadeIn actionWithDuration:0.2], [CCDelayTime actionWithDuration:0.4], [CCFadeTo actionWithDuration:0.3 opacity:50], nil]];
    
    CCLabelTTF *startLabel = [CCLabelTTF labelWithString:@"Touch\nTo\nStart" fontName:@font fontSize:30 dimensions:CGSizeMake(150, 150) hAlignment:kCCTextAlignmentCenter];
    startLabel.opacity = 110;
    startLabel.position = ccp(160, MXSafeY(0.31));
    [_titleLayer addChild:startLabel];
    
    [startLabel runAction:[CCRepeatForever actionWithAction:[CCSequence actions:[CCFadeIn actionWithDuration:0.8], [CCFadeOut actionWithDuration:0.8], nil]]];
    
    NSString *hiScoreStr = [NSString stringWithFormat:@"Hi-Score\n%d", [GameManager sharedGameManager].hiScore];
    
    CCLabelTTF *hiScoreLabel = [CCLabelTTF labelWithString:hiScoreStr fontName:@font fontSize:13 dimensions:CGSizeMake(150, 30) hAlignment:kCCTextAlignmentCenter];
    hiScoreLabel.position = ccp(_winSize.width / 2, MXSafeY(0.60));
    [_titleLayer addChild:hiScoreLabel];
    //[self schedule:@selector(update:)];
}

- (void) parallaxBG {
    self.parallax = [Background background];
    [self addChild:_parallax z:-1];
    [_parallax darkenWallsMainMenu];
}

// Built fresh for every use: an action is autoreleased, and one object can't run twice in a sequence.
- (CCFiniteTimeAction *) flashAction {
    return [CCSequence actions:[CCSpawn actions:[CCFadeIn actionWithDuration:0.09], [CCTintTo actionWithDuration:0.09 red:185 green:185 blue:215], nil], [CCSpawn actions:[CCFadeOut actionWithDuration:0.09], [CCTintTo actionWithDuration:0.09 red:0 green:0 blue:0], nil], nil];
}

- (void) update:(ccTime)dt {
    [_parallax updateVelocity:ccp(0, _speed) delta:dt];
    [_shootingStarsLayer fireShootingStars:dt];
    if (_increaseSpeed) {
        _speed = _speed - 15;
    }
    
    [_playCountLabel setString:[NSString stringWithFormat:@"Play Count: %d", [GameManager sharedGameManager].playCount]];
    
    if (arc4random() % 800 + 1 == 5) {
        if (arc4random() % 2 + 1) {
            [_background2 runAction:[CCSequence actions:[self flashAction], [self flashAction], nil]];
        }
        else {
            [_background2 runAction:[CCSequence actions:[self flashAction], nil]];
        }
    }
    
}

- (void)ccTouchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    //make stars fly by faster before going to the game
    if (_canStartGame && !_leaving) {
        //taps during the fade must not build another game
        _leaving = TRUE;
        _mainMenu.isTouchEnabled = FALSE;
        //_increaseSpeed = TRUE;
        [[SimpleAudioEngine sharedEngine] playEffect:@"MenuStart.m4a"];
        //[self performSelector:@selector(nextScene) withObject:self afterDelay:1.5];
        [[CCDirector sharedDirector] replaceScene:[CCTransitionFade transitionWithDuration:2.5f scene:[Game scene] withColor:ccc3(0, 0, 0)]];
    }
}

- (void) nextScene {
    [[CCDirector sharedDirector] replaceScene:[CCTransitionFade transitionWithDuration:2.5f scene:[EndGame scene] withColor:ccc3(0, 0, 0)]];

    //Testing endgame layout
    //CCScene *endScene = [EndGame scene];
    //[[CCDirector sharedDirector] replaceScene:endScene];
}

- (void) settingsLayer {
    // The icons and the three support rows stack up from the safe bottom, clear of Back (its border tops out
    // about 120 above the safe bottom) and the play count. 40-point rows with 300-wide hit areas.
    CGFloat iconLowY = MXSafeBottom() + 296;
    CGFloat iconTopY = iconLowY + 120;
    CGFloat rowY = MXSafeBottom() + 146;

    //Music
    _BGMButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"BGMOn-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"BGMOn-hd.png"] target:self selector:@selector(BGM)];
    _BGMButton.position = ccp(100, iconTopY);
    
    CCSprite *BGMBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    BGMBorder.position = ccp(100, iconTopY);
    BGMBorder.scale = 0.75;
    BGMBorder.rotation = 110;
    [_settingsLayer addChild:BGMBorder];
    [BGMBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    //Sound
    _SFXButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"SFXOn-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"SFXOn-hd.png"] target:self selector:@selector(SFX)];
    _SFXButton.position = ccp(220, iconTopY);
    
    CCSprite *SFXBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    SFXBorder.position = ccp(220, iconTopY);
    SFXBorder.scale = 0.75;
    SFXBorder.rotation = 210;
    [_settingsLayer addChild:SFXBorder];
    [SFXBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
        
    //Stats
    CCMenuItemSprite *statsButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Stats-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"Stats-hd.png"] target:self selector:@selector(stats:)];
    statsButton.position = ccp(100, iconLowY);

    CCSprite *statsBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    statsBorder.position = ccp(100, iconLowY);
    statsBorder.scale = 0.75;
    statsBorder.rotation = 86;
    [_settingsLayer addChild:statsBorder];
    [statsBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    //Game Center
    CCMenuItemSprite *gameCenterButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"GamecenterIcon-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"GamecenterIcon-hd.png"] target:self selector:@selector(showLeaderBoard:)];
    gameCenterButton.position = ccp(220, iconLowY);
    
    CCSprite *gameCenterBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    gameCenterBorder.position = ccp(220, iconLowY);
    gameCenterBorder.scale = 0.75;
    [_settingsLayer addChild:gameCenterBorder];
    [gameCenterBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];

    //iCloud
    CCMenuItemSprite *synciCloudButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"iCloud-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"iCloud-hd.png"] target:self selector:@selector(syncToiCloud:)];
    synciCloudButton.position = ccp(160, 140);
    //TURNED OFF TEMPORARILY
//    synciCloudButton.isEnabled = FALSE;

//    CCSprite *iCloudBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
//    iCloudBorder.position = ccp(160, 140);
//    iCloudBorder.scale = 0.75;
//    [_settingsLayer addChild:iCloudBorder];
//    [iCloudBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    //Support
    CCMenuItem *contactRow = [self supportRow:@"Contact Me" y:rowY + 80 selector:@selector(contactMe:)];
    CCMenuItem *followRow = [self supportRow:@"Follow @_whizbangapps on X" y:rowY + 40 selector:@selector(followOnX:)];
    CCMenuItem *rateRow = [self supportRow:@"Rate Mach X" y:rowY selector:@selector(rateApp:)];

    _settingsMenu = [CCMenu menuWithItems:_BGMButton, _SFXButton, statsButton, gameCenterButton, contactRow, followRow, rateRow, nil];
    _settingsMenu.position = ccp(0, 0);
    [_settingsLayer addChild:_settingsMenu z:4];
}

- (CCMenuItem *) supportRow:(NSString *)title y:(CGFloat)y selector:(SEL)selector {
    CCLabelTTF *label = [CCLabelTTF labelWithString:title fontName:@font fontSize:16 dimensions:CGSizeMake(300, 40) hAlignment:kCCTextAlignmentCenter vAlignment:kCCVerticalTextAlignmentCenter];
    label.color = ccWHITE;
    // The menu's walls scroll behind the rows, so a dark edge keeps the white text readable.
    [label setFontFillColor:ccWHITE updateImage:false];
    [label enableStrokeWithColor:ccc3(8, 20, 48) size:2 updateImage:false];
    [label enableShadowWithOffset:CGSizeMake(0, -1) opacity:0.8 blur:2 updateImage:true];
    CCMenuItemLabel *row = [CCMenuItemLabel itemWithLabel:label target:self selector:selector];
    row.position = ccp(160, y);
    return row;
}

- (void) openSupportURL:(NSURL *)url {
#if DEBUG
    NSLog(@"SUPPORT open %@", url.absoluteString);
#endif
    if (!url) return;
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
#if DEBUG
        NSLog(@"SUPPORT opened %d %@", success, url.absoluteString);
#endif
        // With no mail app set up, mailto: fails silently, so show the address instead.
        if (!success && [url.scheme isEqualToString:@"mailto"])
            [self showContactAddress];
    }];
}

- (void) showContactAddress {
    NSString *address = @"hello@whizbangapps.dev";
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Contact Me" message:[NSString stringWithFormat:@"No mail app is set up. Email %@ and include your device and app version.", address] preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Copy Address" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [UIPasteboard generalPasteboard].string = address;
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [[CCDirector sharedDirector] presentViewController:alert animated:YES completion:nil];
}

- (void) contactMe:(id)sender {
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *model = [NSString stringWithUTF8String:systemInfo.machine];
    NSString *simulatorModel = [[[NSProcessInfo processInfo] environment] objectForKey:@"SIMULATOR_MODEL_IDENTIFIER"];
    if (simulatorModel.length) model = simulatorModel;
    NSDictionary *info = [[NSBundle mainBundle] infoDictionary];
    NSString *body = [NSString stringWithFormat:@"Device: %@ (iOS %@)\nApp version: %@ (%@)\n\nFeedback:\n\n", model, [[UIDevice currentDevice] systemVersion], info[@"CFBundleShortVersionString"], info[@"CFBundleVersion"]];
    NSURLComponents *components = [[NSURLComponents alloc] init];
    components.scheme = @"mailto";
    components.path = @"hello@whizbangapps.dev";
    components.queryItems = @[[NSURLQueryItem queryItemWithName:@"subject" value:@"Feedback"], [NSURLQueryItem queryItemWithName:@"body" value:body]];
    [self openSupportURL:components.URL];
    [components release];
}

- (void) followOnX:(id)sender {
    [self openSupportURL:[NSURL URLWithString:@"https://x.com/_whizbangapps"]];
}

- (void) rateApp:(id)sender {
    [self openSupportURL:[NSURL URLWithString:@"https://apps.apple.com/app/id607368217?action=write-review"]];
}

- (void) stats:(id)sender {

    _settingsMenu.isTouchEnabled = FALSE;
    [_settingsLayer runAction:[CCFadeOut actionWithDuration:0.3f]];
    
    NSString *statsNameStr = [NSString stringWithFormat:@"Obstacles Dodged\n%d\nCredits Collected\n%d\nPowerups Collected\n%d\nTime Survived\n%d\nTotal Distance\n%d", [GameManager sharedGameManager].totalObstaclesPassed, [GameManager sharedGameManager].totalCreditsCollected, [GameManager sharedGameManager].totalPowerupsCollected, [GameManager sharedGameManager].totalTimePlayed, [GameManager sharedGameManager].totalDistance];
    CCLabelTTF *statsNameLabel = [CCLabelTTF labelWithString:statsNameStr fontName:@font fontSize:20 dimensions:CGSizeMake(200, _winSize.height) hAlignment:kCCTextAlignmentCenter];
    statsNameLabel.position = ccp(_winSize.width / 2, _winSize.height / 4);
    statsNameLabel.tag = kStatsNameLabel;
    [_statsLayer addChild:statsNameLabel];
}

- (void) BGM {
    [GameManager sharedGameManager].isMusicOff = ![GameManager sharedGameManager].isMusicOff;
    
    if ([GameManager sharedGameManager].isMusicOff) {
        //Music is off
        [_BGMButton setNormalImage:[CCSprite spriteWithFile:@"BGMOff-hd.png"]];
        //Turn music off
        [SimpleAudioEngine sharedEngine].backgroundMusicVolume = 0;
    }
    else {
        //Turn music on
        [_BGMButton setNormalImage:[CCSprite spriteWithFile:@"BGMOn-hd.png"]];
        [SimpleAudioEngine sharedEngine].backgroundMusicVolume = 1;
    }
    [[GameManager sharedGameManager] saveGameData];
}

- (void) SFX {
    [GameManager sharedGameManager].isSoundEffectsOff = ![GameManager sharedGameManager].isSoundEffectsOff;

    if ([GameManager sharedGameManager].isSoundEffectsOff) {
        //SFX is off
        [_SFXButton setNormalImage:[CCSprite spriteWithFile:@"SFXOff-hd.png"]];
        [SimpleAudioEngine sharedEngine].effectsVolume = 0;
    }
    else {
        [_SFXButton setNormalImage:[CCSprite spriteWithFile:@"SFXOn-hd.png"]];
        [SimpleAudioEngine sharedEngine].effectsVolume = 1;
    }
    
    [[GameManager sharedGameManager] saveGameData];
}

- (void) BGMCheck {
    
    if ([GameManager sharedGameManager].isMusicOff) {
        //Music is off
        [_BGMButton setNormalImage:[CCSprite spriteWithFile:@"BGMOff-hd.png"]];
        //Turn music off
        [SimpleAudioEngine sharedEngine].backgroundMusicVolume = 0;
    }
    else {
        //Turn music on
        [_BGMButton setNormalImage:[CCSprite spriteWithFile:@"BGMOn-hd.png"]];
        [SimpleAudioEngine sharedEngine].backgroundMusicVolume = 1;
    }
    [[GameManager sharedGameManager] saveGameData];
}

- (void) SFXCheck {
    if ([GameManager sharedGameManager].isSoundEffectsOff) {
        //SFX is off
        [_SFXButton setNormalImage:[CCSprite spriteWithFile:@"SFXOff-hd.png"]];
        [SimpleAudioEngine sharedEngine].effectsVolume = 0;
    }
    else {
        [_SFXButton setNormalImage:[CCSprite spriteWithFile:@"SFXOn-hd.png"]];
        [SimpleAudioEngine sharedEngine].effectsVolume = 1;
    }
    
    [[GameManager sharedGameManager] saveGameData];
}

- (void) menu {    
    // The buttons sit above the Play Count line, which sits above the home indicator.
    CGFloat buttonY = MXSafeBottom() + 78;
    
    //FACEBOOK BUTTON
    CCMenuItemSprite *facebookButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Facebook-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"Facebook-hd.png"] target:self selector:@selector(facebookButton)];
    facebookButton.position = ccp(100, buttonY);
    facebookButton.tag = kFacebookButton;
    facebookButton.scale = 0.8;
    
    CCSprite *facebookBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    facebookBorder.position = ccp(100, buttonY);
    facebookBorder.scale = 0.6;
    facebookBorder.tag = kFacebookBorder;
    [self addChild:facebookBorder];
    [facebookBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    //SETTINGS BUTTON
    CCMenuItemSprite *settingsButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Settings-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"Settings-hd.png"] target:self selector:@selector(settings:)];
    settingsButton.position = ccp(220, buttonY);
    settingsButton.tag = kSettingsButton;
    
    CCSprite *settingsBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    settingsBorder.position = ccp(220, buttonY);
    settingsBorder.scale = 0.75;
    settingsBorder.tag = kSettingsBorder;
    settingsBorder.rotation = 130;
    [self addChild:settingsBorder];
    [settingsBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];

    //BACK BUTTON
    CCMenuItemSprite *backButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Back-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"Back-hd.png"] target:self selector:@selector(back:)];
    backButton.opacity = 0;
    backButton.position = ccp(70, buttonY);
    backButton.tag = kBackButton;
    backButton.isEnabled = FALSE;
    
    // The back button's own border, shown only while the back button is
    CCSprite *backBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    backBorder.position = ccp(70, buttonY);
    backBorder.rotation = 40;
    backBorder.tag = kBackBorder;
    backBorder.scale = 0.75;
    backBorder.opacity = 0;
    [self addChild:backBorder];
    [backBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    _mainMenu = [CCMenu menuWithItems:settingsButton, backButton, facebookButton, nil];
    _mainMenu.position = ccp(0, 0);
    [self addChild:_mainMenu z:4];
    
}

- (void) syncToiCloud:(id) sender {
    if ([GameManager sharedGameManager].iCloudTimestamp == NULL) {
        NSDate *newDate = [NSDate date];

        if ([SDCloudUserDefaults objectForKey:@"IcloudTimestamp"] == NULL) {
//            NSLog(@"NEW INSTALL");
            [SDCloudUserDefaults setObject:newDate forKey:@"IcloudTimestamp"];
            [[GameManager sharedGameManager] setICloudTimestamp:newDate];
        }
        //[[GameManager sharedGameManager] setICloudTimestamp:newDate];
    }
    //if timestamp exists then save data to the cloud
    if ([SDCloudUserDefaults objectForKey:@"IcloudTimestamp"] != NULL) {
//        if local timestamp is not NULL
        if ([GameManager sharedGameManager].iCloudTimestamp == NULL) {
//            NSLog(@"New device");
//            NSLog(@"RETREIVING DATA");
//            NEW DEVICE if icloud timestamp exists but doesn't exist on the device, then DOWNLOAD data
//            NSLog(@"%d", [SDCloudUserDefaults integerForKey:@"PlayCount"]);
//            NSLog(@"%@", [GameManager sharedGameManager].iCloudTimestamp);
            //[GameManager sharedGameManager].totalCredits = [SDCloudUserDefaults integerForKey:@"TotalCredits"];
            
            [GameManager sharedGameManager].playCount = [SDCloudUserDefaults integerForKey:@"PlayCount"];
        }
    }
    if ([SDCloudUserDefaults objectForKey:@"IcloudTimestamp"] != NULL) {
        //        if local timestamp is not NULL and icloud timestamp is not NULL then save data to cloud
        if ([GameManager sharedGameManager].iCloudTimestamp != NULL) {
//            NSLog(@"SAVING DATA");
//            Do I need this? Data gets saved after game is finished
        }
    }
    
    [SDCloudUserDefaults synchronize];
    [[GameManager sharedGameManager] saveGameData];
    
    //NSLog(@"Timestamp %f", [[SDCloudUserDefaults objectForKey:@"IcloudTimestamp"] timeIntervalSinceNow]);
}

- (void) printiCloudDictionary {
    NSUbiquitousKeyValueStore *iCloudStore = [NSUbiquitousKeyValueStore defaultStore];
    NSDictionary *iCloudDict = [iCloudStore dictionaryRepresentation];
    if (iCloudDict) {
        NSLog(@"iCloud dictionary contents:%@", [iCloudDict description]);
    } else {
        NSLog(@"iCloud dictionary not found.");
    }
}
     
- (void) settings:(id) sender {    
    _canStartGame = FALSE;
    
    // A quick Back then Settings (or the reverse) must not leave the layers or buttons half way
    [_titleLayer stopAllActions];
    [_settingsLayer stopAllActions];
    [_statsLayer stopAllActions];

    [[SimpleAudioEngine sharedEngine] playEffect:@"MenuStart.m4a"];
    [_settingsLayer runAction:[CCFadeIn actionWithDuration:0.4f]];
    _settingsMenu.isTouchEnabled = TRUE;
    [_titleLayer runAction:[CCEaseSineIn actionWithAction:[CCMoveTo actionWithDuration:0.4f position:ccp(-320,0)]]];
    [_settingsLayer runAction:[CCEaseSineIn actionWithAction:[CCMoveTo actionWithDuration:0.4f position:ccp(0,0)]]];
    [_statsLayer runAction:[CCEaseSineIn actionWithAction:[CCMoveTo actionWithDuration:0.4f position:ccp(0,0)]]];
    
    //Fade out facebook button and settings button
    for (int i = kSettingsButton; i <= kFacebookButton; i++) {
        CCMenuItemSprite *menuButton = (CCMenuItemSprite *)[_mainMenu getChildByTag:i];
        [menuButton stopAllActions];
        [menuButton runAction:[CCFadeOut actionWithDuration:0.4f]];
        menuButton.isEnabled = FALSE;
    }
    
    for (int i = kFacebookBorder; i <= kSettingsBorder; i++) {
        CCSprite *menuBorder = (CCSprite *)[self getChildByTag:i];
        [menuBorder stopActionByTag:kBorderFadeTag];
        CCFadeOut *fadeOut = [CCFadeOut actionWithDuration:0.4f];
        fadeOut.tag = kBorderFadeTag;
        [menuBorder runAction:fadeOut];
    }
    
    [self fadeInBackButton];
}

- (void) fadeInBackButton {
    //show back button
    CCMenuItemSprite *backButton = (CCMenuItemSprite *)[_mainMenu getChildByTag:kBackButton];
    
    CCCallBlockN * actionMoveDone = [CCCallBlockN actionWithBlock:^(CCNode *node) {
        [backButton runAction:[CCFadeIn actionWithDuration:0.4f]];
    }];
    [backButton runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.4f], actionMoveDone, nil]];
    backButton.isEnabled = TRUE;
    
    CCSprite *backBorder = (CCSprite *)[self getChildByTag:kBackBorder];
    [backBorder stopActionByTag:kBorderFadeTag];
    CCSequence *borderFade = [CCSequence actions:[CCDelayTime actionWithDuration:0.4f], [CCFadeIn actionWithDuration:0.4f], nil];
    borderFade.tag = kBorderFadeTag;
    [backBorder runAction:borderFade];
}

- (void) back:(id) sender {
    
    //Fade out back button and its border. A fade-in still waiting to start is cancelled so it can't bring them back.
    CCMenuItemSprite *backButton = (CCMenuItemSprite*) sender;
    [backButton stopAllActions];
    [backButton runAction:[CCFadeOut actionWithDuration:0.4f]];
    CCSprite *backBorder = (CCSprite *)[self getChildByTag:kBackBorder];
    [backBorder stopActionByTag:kBorderFadeTag];
    CCFadeOut *backBorderFade = [CCFadeOut actionWithDuration:0.4f];
    backBorderFade.tag = kBorderFadeTag;
    [backBorder runAction:backBorderFade];
    //Disable back button
    backButton.isEnabled = FALSE;
    _canStartGame = TRUE;

    //move title and setting layers to the right
    [_titleLayer stopAllActions];
    [_settingsLayer stopAllActions];
    [_titleLayer runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.2f], [CCEaseSineIn actionWithAction:[CCMoveTo actionWithDuration:0.4f position:ccp(0,0)]], nil]];
    [_settingsLayer runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.2f], [CCEaseSineIn actionWithAction:[CCMoveTo actionWithDuration:0.4f position:ccp(320,0)]], nil]];
    [_statsLayer removeChildByTag:kStatsNameLabel cleanup:YES];
    
    //Fade In borders
    for (int i = kFacebookBorder; i <= kSettingsBorder; i++) {
        CCSprite *border = (CCSprite *)[self getChildByTag:i];
        [border stopActionByTag:kBorderFadeTag];
        CCSequence *borderFadeIn = [CCSequence actions:[CCDelayTime actionWithDuration:0.4f], [CCFadeIn actionWithDuration:0.4f], nil];
        borderFadeIn.tag = kBorderFadeTag;
        [border runAction:borderFadeIn];
    }
    
    //Bring back main menu
    CCMenuItemSprite *facebookButton = (CCMenuItemSprite *)[_mainMenu getChildByTag:kFacebookButton];
    facebookButton.isEnabled = TRUE;
    [facebookButton stopAllActions];
    [facebookButton runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.4f], [CCFadeIn actionWithDuration:0.4f], nil]];
    
    CCMenuItemSprite *settingsButton = (CCMenuItemSprite *)[_mainMenu getChildByTag:kSettingsButton];
    settingsButton.isEnabled = TRUE;
    [settingsButton stopAllActions];
    [settingsButton runAction:[CCSequence actions:[CCDelayTime actionWithDuration:0.4f], [CCFadeIn actionWithDuration:0.4f], nil]];
    
}

//GAMECENTER STUFF!!!

- (void) showLeaderBoard:(id) sender {
    [self showLeaderBoardGameCenter:@"machx.topScores"];
}

- (void) showLeaderBoardGameCenter:(NSString *) leaderboardKey {
    // Signed out, there is no leaderboard to show, so say why.
    if (![GKLocalPlayer localPlayer].isAuthenticated) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Game Center" message:@"Sign in to Game Center in the Settings app to see the leaderboard." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [[CCDirector sharedDirector] presentViewController:alert animated:YES completion:nil];
        return;
    }
    GKGameCenterViewController *leaderboardController =
        [[[GKGameCenterViewController alloc] initWithLeaderboardID:leaderboardKey
                                                       playerScope:GKLeaderboardPlayerScopeGlobal
                                                         timeScope:GKLeaderboardTimeScopeAllTime] autorelease];
    leaderboardController.gameCenterDelegate = self;
    [[CCDirector sharedDirector] presentViewController:leaderboardController animated:YES completion:nil];
}

- (void)gameCenterViewControllerDidFinish:(GKGameCenterViewController *)gameCenterViewController
{
    [gameCenterViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void) dealloc {
    // alloc/init in init, then added as children (the parallax is retained by its property)
    [_titleLayer release];
    [_settingsLayer release];
    [_statsLayer release];
    [_shootingStarsLayer release];
    [_parallax release];
    [super dealloc];
}

@end
