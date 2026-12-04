#define WOUND_CUT "cut"
#define WOUND_PIERCE "pierce"
#define WOUND_BRUISE "bruise"

/// Blood lost per second
#define WOUND_BLEED_RATE(wound) ((wound).damage / 10)
/// Damage of a cut that bleeds at this rate
#define CUT_DAMAGE_FOR_BLEED_RATE(rate) ((rate) * 10)
#define WOUND_BLEED_SECONDS(damage) ((damage) * 2)

/// A cut this big counts as a skin incision for surgery
#define WOUND_INCISION_CUT_DAMAGE 20
/// A cut this big counts as opened skin for surgery
#define WOUND_INCISION_OPEN_DAMAGE 30
