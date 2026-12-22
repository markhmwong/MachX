//
//  EndGame.m
//  MachX
//
//  Created by Mark Wong on 16/02/13.
//  Copyright 2013 Whizbang. All rights reserved.
//

#import "EndGame.h"

#define font "Walkway Bold"

@implementation EndGame

typedef enum menuButtons {
    kBackButton,
    kTwitterButton,
    kRetryButton
} menuButtons;

@synthesize viewController;
@synthesize parallax = _parallax;
+(CCScene *) scene
{
	// 'scene' is an autorelease object.
	CCScene *scene = [CCScene node];
	
	// 'layer' is an autorelease object.
	EndGame *layer = [EndGame node];
    [scene addChild: layer];

    
    
	// return the scene
	return scene;
}

- (id) init {
    if((self=[super init])) {
        _winSize = [CCDirector sharedDirector].winSize;
        _xpManager = [XPManager sharedXPManager];
        _playerStats = [PlayerStats sharedXPManager];

        //Credits
        //_creditsCollected = [_playerStats getCredits];
        
        //For Twitter
        viewController = [[UIViewController alloc] init];
        
        //Stats
        [self submitToGameCenter];
        [self checkHiScore];
        [self updateGameStats];
        
        // No peek at the next page, the dots show there is one. They sit between the page and the buttons.
        _scrollerMenu = [CCScrollLayer nodeWithLayers:[self scrollPages] widthOffset:0];
        _scrollerMenu.showPagesIndicator = TRUE;
        _scrollerMenu.pagesIndicatorPosition = ccp(160, MXSafeBottom() + 88);
        [self addChild:_scrollerMenu];
        
        //parallaxbg
        self.parallax = [Background background];
        [self addChild:_parallax z:-1];
        
        _background = [CCLayerColor layerWithColor:ccc4(80, 100, 200, 255)];
        [self addChild:_background z:-10];
        
        [_background runAction:[CCRepeatForever actionWithAction:[CCSequence actions:[CCDelayTime actionWithDuration:15], [CCTintTo actionWithDuration:20 red:40 green:60 blue:135], [CCDelayTime actionWithDuration:15], [CCTintTo actionWithDuration:15 red:30 green:40 blue:80], nil]]];
        
        [self showButtons];
        
        //iCloud
        //[self updateiCloud];
        //[self loadFromiCloud];
        
        [self scheduleUpdate];
    }
    return self;
}

- (void) checkHiScore {
    if ([GameManager sharedGameManager].distanceTraveled > [GameManager sharedGameManager].hiScore) {
        [GameManager sharedGameManager].hiScore = [GameManager sharedGameManager].distanceTraveled;
        [[GameManager sharedGameManager] saveGameData];
    }
}

- (void) submitToGameCenter {
    [[GameKitHelper sharedGameKitHelper] submitScore:[_playerStats getDistance] category:@"machx.topScores"];//sends the high score to game center
}

- (NSArray *) scrollPages {
    _scoresLayer = [CCLayer node];
    _scoresLayer.position = ccp(0, 0);
    [self showTitles];
    [self showMissionBorder];
    [self showDistance];
    [self showCredits];
    
    _statsLayer = [CCLayer node];
    _statsLayer.position = ccp(320, 0);
    
    //This run's numbers, the lifetime totals are on the main menu stats page
    NSString *statsNameStr = [NSString stringWithFormat:@"Obstacles Dodged\n%d\nCredits Collected\n%d\nPowerups Collected\n%d\nTime Survived\n%d\nDistance\n%d", [GameManager sharedGameManager].obstaclesPassed, [GameManager sharedGameManager].creditsCollectedThisGame, [GameManager sharedGameManager].powerupsCollected, [GameManager sharedGameManager].timePlayedThisGame, [GameManager sharedGameManager].distanceTraveled];

    CCLabelTTF *statsLabel = [CCLabelTTF labelWithString:statsNameStr fontName:@font fontSize:20 dimensions:CGSizeMake(200, _winSize.height * 0.8) hAlignment:kCCTextAlignmentCenter];
    statsLabel.position = ccp(160, _winSize.height / 3);
    //statsNameLabel.tag = kStatsNameLabel;
    [_statsLayer addChild:statsLabel];
    
    return [NSArray arrayWithObjects: _scoresLayer, _statsLayer, nil];
}

- (void) loadFromiCloud {
    //NSString * playCount = [SDCloudUserDefaults objectForKey:@"NumberOfTimesPlayed"];
    //[SDCloudUserDefaults synchronize];
}

- (void) updateiCloud {
    [SDCloudUserDefaults setInteger:[GameManager sharedGameManager].playCount forKey:@"PlayCount"];
    [SDCloudUserDefaults setInteger:[GameManager sharedGameManager].totalCredits forKey:@"TotalCredits"];
    [SDCloudUserDefaults synchronize];
}

- (void) updateGameStats {
    //Runs once per finished run, and is the only place the lifetime totals grow.
    //Obstacles
    [[GameManager sharedGameManager] setObstaclesPassed:[_playerStats getObstacles]];
    [[GameManager sharedGameManager] setTotalObstaclesPassed:[GameManager sharedGameManager].totalObstaclesPassed + [_playerStats getObstacles]];
    [_playerStats setObstacles:0];
    
    //Distance travelled in game
    [[GameManager sharedGameManager] setDistanceTraveled:[_playerStats getDistance]];
    [[GameManager sharedGameManager] setTotalDistance:[GameManager sharedGameManager].totalDistance + [_playerStats getDistance]];
    
    //Powerups
    [[GameManager sharedGameManager] setPowerupsCollected:[_playerStats getPowerups]];
    [[GameManager sharedGameManager] setTotalPowerupsCollected:[GameManager sharedGameManager].totalPowerupsCollected + [_playerStats getPowerups]];
    [_playerStats setPowerups:0];
    
    //Time
    [[GameManager sharedGameManager] setTotalTimePlayed:[GameManager sharedGameManager].totalTimePlayed + [GameManager sharedGameManager].timePlayedThisGame];
    
    //Credits: the saved balance and the lifetime count both take this run once
    [[GameManager sharedGameManager] setTotalCredits:[GameManager sharedGameManager].totalCredits + [GameManager sharedGameManager].creditsCollectedThisGame];
    [[GameManager sharedGameManager] setTotalCreditsCollected:[GameManager sharedGameManager].totalCreditsCollected + [GameManager sharedGameManager].creditsCollectedThisGame];
    
    //get playCount
    [GameManager sharedGameManager].playCount++;
    [[GameManager sharedGameManager] saveGameData];
}

- (void) tweetSL {
    // Twitter/Social framework sharing is gone on modern iOS; use the system share sheet.
    NSString *tweetStr;
    switch (arc4random() % 5) {
        case 0:
            tweetStr = [NSString stringWithFormat:@"I reached %dm in an intense game of Mach X! Try and beat that!", [_playerStats getDistance]];
            break;
        case 1:
            tweetStr = [NSString stringWithFormat:@"I reached %dm in an intense game of Mach X! Woohoo!", [_playerStats getDistance]];
            break;
        case 2:
            tweetStr = [NSString stringWithFormat:@"Think you can beat %dm in an intense game of Mach X?", [_playerStats getDistance]];
            break;
        case 3:
            tweetStr = [NSString stringWithFormat:@"Yeah I reached %dm in Mach X... oh so you heard.. Just making sure!", [_playerStats getDistance]];
            break; 
        case 4:
            tweetStr = [NSString stringWithFormat:@"YYEEAAAHHH! I got %dm in Mach X. You like that? Cause I do!", [_playerStats getDistance]];
            break;
        default:
            tweetStr = [NSString stringWithFormat:@"I reached %dm in an intense game of Mach X! Try and beat that!", [_playerStats getDistance]];
            break;
    }
    
    UIActivityViewController *shareSheet = [[[UIActivityViewController alloc] initWithActivityItems:@[tweetStr] applicationActivities:nil] autorelease];

    UIViewController *presenter = [CCDirector sharedDirector];
    // iPad presents the share sheet as a popover, which needs an anchor.
    shareSheet.popoverPresentationController.sourceView = presenter.view;
    shareSheet.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(presenter.view.bounds), CGRectGetMidY(presenter.view.bounds), 1, 1);
    [presenter presentViewController:shareSheet animated:YES completion:nil];
}

- (void) showButtons {
    // Clear of the home indicator
    CGFloat buttonY = MXSafeBottom() + 40;
    
    //Back Button
    CCMenuItemSprite *backButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Back-hd.png"]selectedSprite:[CCSprite spriteWithFile:@"Back-hd.png"] target:self selector:@selector(Back)];
    backButton.position = ccp(60, buttonY);
    backButton.tag = kBackButton;

    CCSprite *backBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    backBorder.position = ccp(60, buttonY);
    backBorder.scale = 0.55f;
    [backBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:8.0f angle:360]]];
    [backBorder runAction:[CCFadeIn actionWithDuration:0.20f]];
    [self addChild:backBorder];
    
    CCMenuItemImage *tweetButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"twitterIcon-hd.png"] selectedSprite:[CCSprite spriteWithFile:@"twitterIcon-hd.png"] target:self selector:@selector(tweetSL)];
    tweetButton.position = ccp(160, buttonY);
    tweetButton.tag = kTwitterButton;
    
    CCSprite *tweetBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    tweetBorder.position = ccp(160, buttonY);
    tweetBorder.scale = 0.55;
    [self addChild:tweetBorder];
    [tweetBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:5 angle:360]]];
    
    CCMenuItemSprite *retryButton = [CCMenuItemSprite itemWithNormalSprite:[CCSprite spriteWithFile:@"Retry-hd.png"]selectedSprite:[CCSprite spriteWithFile:@"Retry-hd.png"] target:self selector:@selector(Restart)];
    retryButton.tag = kRetryButton;
    retryButton.scale = 0.6;
    retryButton.position = ccp(260, buttonY);
    
    CCSprite *retryBorder = [CCSprite spriteWithFile:@"ButtonBorder-hd.png"];
    retryBorder.position = ccp(260, buttonY);
    retryBorder.scale = 0.55f;
    [retryBorder runAction:[CCRepeatForever actionWithAction:[CCRotateBy actionWithDuration:8.0f angle:360]]];
    [self addChild:retryBorder];
    
    _endGameMenu = [CCMenu menuWithItems:backButton, tweetButton, retryButton, nil];
    _endGameMenu.position = ccp(0,0);
    [self addChild:_endGameMenu];
}

- (void) Back {
    //return back to main menu, once: taps during the fade must not build another scene
    if (!_leaving) {
        _leaving = TRUE;
        [[CCDirector sharedDirector] replaceScene:[CCTransitionFade transitionWithDuration:2.0f scene:[MainScreen scene] withColor:ccc3(0, 0, 0)]];
    }
}

- (void) Restart {
    if (_leaving) {
        return;
    }
    _leaving = TRUE;
    [[CCDirector sharedDirector] replaceScene:[CCTransitionFade transitionWithDuration:2.5f scene:[Game scene] withColor:ccc3(0, 0, 0)]];
}

- (void) showTitles {
    //Score Title
    CCSprite *ScoreTitle = [CCSprite spriteWithFile:@"ScoreTitle-hd.png"];
    ScoreTitle.position = ccp(160, 380);
    [_scoresLayer addChild:ScoreTitle];
    
    //Credits Title
    CCSprite *creditsTitle = [CCSprite spriteWithFile:@"CreditsTitle-hd.png"];
    creditsTitle.position = ccp(160, 300);
    [_scoresLayer addChild:creditsTitle];
    
    //Missions Title
//    CCSprite *missionsTitle = [CCSprite spriteWithFile:@"MissionsTitle-hd.png"];
//    missionsTitle.position = ccp(160, 220);
//    [_scoresLayer addChild:missionsTitle];
}

- (void) showMissionBorder {
//    CCSprite *missionBorder = [CCSprite spriteWithFile:@"MissionBorder-hd.png"];
//    missionBorder.position = ccp(160, 150);
//    [_scoresLayer addChild:missionBorder];
}

- (void) update:(ccTime)dt {
    [_parallax updateVelocity:ccp(0, -15) delta:dt];
}

- (void) showDistance {
    NSString *distance = [NSString stringWithFormat:@"%d", [_playerStats getDistance]];
    CCLabelTTF *distanceLabel = [CCLabelTTF labelWithString:distance fontName:@font fontSize:15 dimensions:CGSizeMake(100.0f, 50.0f) hAlignment:kCCTextAlignmentCenter lineBreakMode:kCCLineBreakModeWordWrap];
    distanceLabel.position = ccp(160, 330);
    [_scoresLayer addChild:distanceLabel];
}

- (void) showCredits {
    NSString *creditsCollected = [NSString stringWithFormat:@"%d", [GameManager sharedGameManager].creditsCollectedThisGame];
    CCLabelTTF *creditsLabel = [CCLabelTTF labelWithString:creditsCollected fontName:@font fontSize:15 dimensions:CGSizeMake(100.0f, 50.0f) hAlignment:kCCTextAlignmentCenter lineBreakMode:kCCLineBreakModeWordWrap];
    creditsLabel.position = ccp(160, 250);
    [_scoresLayer addChild:creditsLabel];
}

- (void) checkMissions {
    //1
    
    //2
    
    //3
}

- (void) dealloc {
    [viewController release]; // alloc/init in init
    [_parallax release]; // retained by its property
    [super dealloc];
}

@end
