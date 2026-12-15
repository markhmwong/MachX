//
//  Economy.h
//  MachX
//
//  Store item prices, in credits. This is the one place to tune them.
//
//  Credits can no longer be bought (T-001), so these are sized against what a
//  run actually earns. Every item is a consumable: one unit is spent per run
//  (Game.mm, the powerup slot handlers decrement the stock).
//
//  EARN RATE PER RUN (estimated from the spawn logic, no telemetry)
//    Coins: Game.mm spawnCoin drops one diamond of 16 or 25 coins (avg 20.5)
//    every arc4random() % 18 + 5 seconds (avg 13.5 s), first one at t = 0.
//    Each coin picked up is worth 1 credit (2 with Double Credits).
//    Level bonus: _machLevel * 20 credits (x2 with Double Credits) when a
//    level's 6 s break ends. Level 1 pays at about 30 s (5 s countdown plus
//    19.5 s event plus 6 s break), then one level every about 26 s.
//
//    Run type          Length   Coins taken   Coins   Bonus        Credits/run
//    New player        45 s     40% of ~70    ~28     L1 = 20      ~50
//    Average player    90 s     65% of ~144   ~93     L1..3 = 120  ~210
//    Good player       180 s    90% of ~287   ~258    L1..6 = 420  ~680
//
//  The coin capture rates and run lengths are assumptions. The level bonus
//  grows with the square of the run length, so longer runs pay far more.
//
//  TARGET: runs of an average player (~210 credits) needed to afford one item.
//    Magnet, Double Credits   about 2 to 3 runs   -> 500
//    Extra Life               about 4 to 6 runs   -> 1000
//    Space Bridge 1000        about 1 run         -> 250
//    Space Bridge 5000        about 3 runs        -> 600
//    Space Bridge 10000       about 6 to 8 runs   -> 1500
//
//  If the earn rate changes (coin spawn timing, level bonus, level length),
//  rescale these to keep the same runs-to-afford.
//

static const int kSpaceBridge1000Price = 250;
static const int kSpaceBridge5000Price = 600;
static const int kSpaceBridge10000Price = 1500;
static const int kCreditMagnetPrice = 500;
static const int kDoubleCreditsPrice = 500;
static const int kExtraLifePrice = 1000;
