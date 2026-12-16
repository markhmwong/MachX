//
//  Background.m
//  CrazyPlanes_cc2
//
//  Created by Mark Wong on 16/10/12.
//  Copyright 2012 Mark Wong. All rights reserved.
//

#import "Background.h"


@implementation Background

@synthesize darkenBG = _darkenBG;
/*
+ (id) backgrounWithGame:(Game*)game {
	return [[[self alloc] initWithBackground:game] autorelease];
}*/

+ (id) background {
    return [[[self alloc] initWithBackground] autorelease];
}

-(id) initWithBackground {
    if (self = [super init]) {

        _newEvent = TRUE;
        _dtEvent = 0.0;
        //self.game = game;
        _darkenBG = FALSE;
        
        _winSize = [CCDirector sharedDirector].winSize;

        _parallax = [[CCParallaxScrollNode alloc] init];
        _parallax_Border = [[CCParallaxScrollNode alloc] init];
        _parallax_Pillar = [[CCParallaxScrollNode alloc] init];
        _parallax_Lights = [[CCParallaxScrollNode alloc] init];
        _parallax_LightBorder = [[CCParallaxScrollNode alloc] init];
        [self clouds];

        
        //Full Screen Backgrounds
        //STARS
        [self scrollTiles:@"ParallaxBackgroundBlur2.png" in:_parallax z:1 ratio:ccp(0,0.01) pos:ccp(0,0) inset:1 setup:^(CCSprite *tile) {
            [tile.texture setAliasTexParameters];
        }];
        
        //FASTER STARS
        [self scrollTiles:@"ParallaxBackground2.png" in:_parallax z:2 ratio:ccp(0,0.03) pos:ccp(0,0) inset:1 setup:nil];
        [self addChild:_parallax z:-4];
        
        //Left Border
        NSArray *borderLeft = [self scrollTiles:@"Border_Long.png" in:_parallax_Border z:2 ratio:ccp(0,0.04) pos:ccp(0,0) inset:1 setup:^(CCSprite *tile) {
            tile.color = ccc3(200, 200, 200);
        }];

        //Right Border
        NSArray *borderRight = [self scrollTiles:@"Border_Long.png" in:_parallax_Border z:2 ratio:ccp(0,0.04) pos:ccp(280,0) inset:1 setup:^(CCSprite *tile) {
            tile.color = ccc3(200, 200, 200);
            tile.flipX = TRUE;
        }];
        _borderTiles = [[borderLeft arrayByAddingObjectsFromArray:borderRight] retain];
        
        //Left Border Glow
        NSArray *glowLeft = [self scrollTiles:@"Border_Glow_Long.png" in:_parallax_Border z:2 ratio:ccp(0,0.04) pos:ccp(0,0) inset:1 setup:^(CCSprite *tile) {
            tile.color = ccc3(220, 220, 220);
        }];
        
        //Right Border Glow
        NSArray *glowRight = [self scrollTiles:@"Border_Glow_Long.png" in:_parallax_Border z:2 ratio:ccp(0,0.04) pos:ccp(270,0) inset:1 setup:^(CCSprite *tile) {
            tile.flipX = TRUE;
            tile.color = ccc3(220, 220, 220);
        }];
        _borderGlowTiles = [[glowLeft arrayByAddingObjectsFromArray:glowRight] retain];
        [self addChild:_parallax_Border z:-1];
        
        //Lights
        NSArray *lightsLeft = [self scrollTiles:@"Wall_Light.png" in:_parallax_Lights z:2 ratio:ccp(0,0.04) pos:ccp(1, 0) inset:1 setup:^(CCSprite *tile) {
            tile.opacity = 200;
        }];
        
        NSArray *lightsRight = [self scrollTiles:@"Wall_Light.png" in:_parallax_Lights z:2 ratio:ccp(0,0.04) pos:ccp(308, 0) inset:1 setup:^(CCSprite *tile) {
            tile.flipX = TRUE;
        }];
        _lightTiles = [[lightsLeft arrayByAddingObjectsFromArray:lightsRight] retain];
        [self addChild:_parallax_Lights z:0];
        
        [self scrollTiles:@"ThinBorder.png" in:_parallax_LightBorder z:2 ratio:ccp(0,0.04) pos:ccp(-1,0) inset:1 setup:nil];
        [self scrollTiles:@"ThinBorder.png" in:_parallax_LightBorder z:2 ratio:ccp(0,0.04) pos:ccp(317,0) inset:1 setup:^(CCSprite *tile) {
            tile.flipX = TRUE;
        }];
        [self addChild:_parallax_LightBorder z:0];        
        
        //Pillar
        _pillarTiles = [[self scrollTiles:@"Pillar_Long.png" in:_parallax_Pillar z:1 ratio:ccp(0,0.04) pos:ccp(40, 0) inset:1 setup:nil] retain];
        [self addChild:_parallax_Pillar z:-3];
        
        _opticalLense = [CCSprite spriteWithFile:@"opticalLense-hd.png"];
        _opticalLense.position = ccp(80, _winSize.height * 1.1);
        _opticalLense.opacity = 255;
        _opticalLense.scale = 0.7;
        [self addChild:_opticalLense z:-4];
        _lenseSpawn = TRUE;

    }
    return self;
}

// One scrolling layer: enough tiles of a picture to cover the screen height at any scroll position.
// The scroll node overlaps tiles by `inset` and wraps a tile to the top of the set once it has left the bottom,
// so N tiles cover (N-1) tile heights. The clouds multiply into what is behind them, so they use an inset of 0
// (an overlap would darken twice). `setup` runs on every tile, so each one is tinted and flipped alike.
- (NSMutableArray *) scrollTiles:(NSString *)file in:(CCParallaxScrollNode *)scroll z:(NSInteger)z ratio:(CGPoint)ratio pos:(CGPoint)pos inset:(CGFloat)inset setup:(void (^)(CCSprite *tile))setup {
    NSMutableArray *tiles = [NSMutableArray array];
    CCArray *objects = [CCArray arrayWithCapacity:4];
    int count = 2;
    for (int i = 0; i < count; i++) {
        CCSprite *tile = [CCSprite spriteWithFile:file];
        if (setup) {
            setup(tile);
        }
        if (i == 0) {
            CGFloat step = tile.contentSize.height - inset;
            count = (int)ceil((_winSize.height + 6) / step) + 1; // 6 pt spare above the screen: the Game layer shakes by up to 3
            count = MAX(count, 2);
#if DEBUG
            NSLog(@"UIAUDIT background %@ tile %.1fx%.1f, %d tiles for %.0f", file, tile.contentSize.width, tile.contentSize.height, count, _winSize.height);
#endif
        }
        [objects addObject:tile];
        [tiles addObject:tile];
    }
    [scroll addInfiniteScrollWithObjects:objects Z:z Ratio:ratio Pos:pos Dir:ccp(0,1) RelVelocity:ccp(0,0) Padding:ccp(-inset,-inset)];
    return tiles;
}

// An action object can't run on more than one node, so every tile gets a fresh one.
- (void) runOnTiles:(NSArray *)tiles action:(CCAction *(^)(void))makeAction {
    for (CCSprite *tile in tiles) {
        [tile runAction:makeAction()];
    }
}

- (void) dealloc {
    [_borderTiles release];
    [_borderGlowTiles release];
    [_pillarTiles release];
    [_lightTiles release];
    // alloc/init in init, then added as children
    [_parallax release];
    [_parallax_Border release];
    [_parallax_Pillar release];
    [_parallax_Lights release];
    [_parallax_LightBorder release];
    [_env_clouds release];
    [super dealloc];
}

- (void) updateVelocity:(CGPoint)position delta:(ccTime)dt {
    [_parallax updateWithVelocity:position AndDelta:dt];
    [_parallax_Border updateWithVelocity:position AndDelta:dt];
    [_parallax_Pillar updateWithVelocity:position AndDelta:dt];
    [_parallax_LightBorder updateWithVelocity:position AndDelta:dt];
    [_parallax_Lights updateWithVelocity:ccp(position.x, position.y-5) AndDelta:dt];
    
    //timeEvent
    if (_newEvent && _dtEvent > _nextEvent) {
        _dtEvent = 0.0;
        _nextEvent = arc4random() % (30 - 25) + 25;
        //NSLog(@"New Event");
    }
    
    //speed (slow)
    //side
    
    if (arc4random() % 300 <= 10 && _lenseSpawn) {
        _lenseFlag = TRUE;
        _lenseSpawn = FALSE;
        _lenseFinish = FALSE;
        switch (arc4random() % 2 + 1) {
            case 1:
                opticalLenseX = _winSize.width * 0.3;
                break;
            case 2:
                _opticalLense.flipX = TRUE;
                opticalLenseX = _winSize.width * 0.85;
                break;
            default:
                break;
        }
        opticalLenseY = _winSize.height * 1.1;
    }
    
    //run optical lense
    if (_lenseFlag) {
        opticalLenseY = opticalLenseY - 0.2;
        _opticalLense.position = ccp(opticalLenseX, opticalLenseY);
        if (opticalLenseY < -50) {
            _lenseFinish = TRUE;
        }
    }
    
    if (_time > 3) {
        //CCSprite *test = (CCSprite*)[_parallax getChildByTag:1];
        //NSLog(@"%f", test.position.y);
        //next mach level
        //need a boolean to enable this
        //if (test.position.y < 0) {
            //change bg
            //[smallStars setTexture:_tex];
        //}
    }
    
    _time += dt;
    _dtEvent += dt;
}

- (void) darkenWalls {
    [self runOnTiles:_borderTiles action:^{ return [CCSequence actions:[CCTintTo actionWithDuration:0.9f red:255 green:255 blue:255], [CCDelayTime actionWithDuration:1.2], [CCTintTo actionWithDuration:0.25f red:150 green:150 blue:150], nil]; }];
    [self runOnTiles:_borderGlowTiles action:^{ return [CCSequence actions:[CCTintTo actionWithDuration:0.7f red:255 green:255 blue:255], [CCDelayTime actionWithDuration:1.2], [CCTintTo actionWithDuration:0.25f red:180 green:180 blue:180], nil]; }];
    [self runOnTiles:_pillarTiles action:^{ return [CCTintTo actionWithDuration:2.0f red:150 green:150 blue:150]; }];
}

- (void) redFlashingWalls {
    [self runOnTiles:_borderGlowTiles action:^{ return [CCRepeatForever actionWithAction:[CCSequence actions:[CCTintTo actionWithDuration:0.4 red:190 green:0 blue:0], [CCTintTo actionWithDuration:0.5 red:255 green:255 blue:255], nil]]; }];
}

- (void) darkenWallsMainMenu {
    for (CCSprite *tile in _borderTiles) {
        tile.color = ccc3(150, 150, 150);
    }
    for (CCSprite *tile in _borderGlowTiles) {
        tile.color = ccc3(200, 200, 200);
    }
}

- (void) lightenWalls {
    [self runOnTiles:_borderTiles action:^{ return [CCSequence actions:[CCTintTo actionWithDuration:2.0f red:210 green:210 blue:210], nil]; }];
    [self runOnTiles:_borderGlowTiles action:^{ return [CCSequence actions:[CCTintTo actionWithDuration:0.7f red:255 green:255 blue:255], nil]; }];
    [self runOnTiles:_pillarTiles action:^{ return [CCTintTo actionWithDuration:2.0f red:255 green:255 blue:255]; }];
    
    for (CCSprite *tile in _lightTiles) {
        [tile stopAllActions];
    }
    [self runOnTiles:_lightTiles action:^{ return [CCFadeIn actionWithDuration:0]; }];
}

- (void) turnOffWallLight {
    [self runOnTiles:_lightTiles action:^{
        id flicker = [CCSequence actions:[CCFadeTo actionWithDuration:0.4f opacity:100], [CCDelayTime actionWithDuration:0.4f], [CCFadeTo actionWithDuration:0.1f opacity:200], [CCFadeTo actionWithDuration:0.4f opacity:100], [CCDelayTime actionWithDuration:0.1f], [CCFadeTo actionWithDuration:0.5f opacity:255], nil];
        return [CCRepeatForever actionWithAction:flicker];
    }];
}

- (void) clouds {
    _env_clouds = [[CCParallaxScrollNode alloc] init];
    // The picture's last few rows are transparent, which multiplies to a dark line along each tile edge, so every tile drops them.
    [self scrollTiles:@"Noise.png" in:_env_clouds z:1 ratio:ccp(0,0.06) pos:ccp(0, 0) inset:0 setup:^(CCSprite *tile) {
        CGSize size = tile.contentSize;
        [tile setTextureRect:CGRectMake(0, 0, size.width, size.height - 4)];
        tile.opacity = 180;
        [tile setBlendFunc:(ccBlendFunc){GL_DST_COLOR, GL_ZERO}];
    }];
    [self addChild:_env_clouds z:-4];
}


@end
