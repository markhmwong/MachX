//
//  StoreLayer.h
//  MachX
//
//  Created by Mark Wong on 24/02/13.
//  Copyright 2013 Whizbang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "CCScrollLayer.h"
#import "CCItemsScroller.h"
#import "CCSelectableItem.h"
#import "CCLayerOpaque.h"
#import "GameManager.h"

@interface StoreMenuLayer : CCLayer {
    CGSize _winSize;

    CCLayer *_pageOne;
    CCLayer *_pageThree;
    CCScrollLayer *_scrollerMenu;
    
    CCSprite *_coinIcon;
    
    CCLabelTTF *_coinLabel;
    CCLabelTTF *_disclaimerLabel;
    CCLabelTTF *_itemTitleLabel;
    CCMenuItemSprite *_disclaimerButton;
    CCSprite *_disclaimerIcon;
    CCMenu *_itemMenu;
    CCMenu *_confirmationMenu;
    CCMenu *_slotMenu;
    CCMenu *_inventoryMenu1;
    CCMenu *_inventoryMenu2;
    CCSprite *_inventoryItem1;
    CCSprite *_inventoryItem2;

    BOOL _itemDescription;
    BOOL _disclaimer;
    int _itemState;
    int _inventoryState;
    int _slotState;
    
    BOOL _inventoryOpen;
    CCLabelTTF *_spaceBridge1Stock;
    CCLabelTTF *_spaceBridge2Stock;
    CCLabelTTF *_spaceBridge3Stock;
    CCLabelTTF *_magnetStock;
    CCLabelTTF *_doubleCreditsStock;
    CCLabelTTF *_extraLifeStock;
}

- (void) fadeInStoreLayer;
- (void) fadeOutStoreLayer;
- (void) turnOnMenu;
- (void) turnOffMenu;
- (void) hideScrollerMenuLayer;
- (void) showScrollerMenuLayer;
- (void) cancel;
@end