#define BASIC_MOB_MAX_STAMINALOSS 200

/// Delete mob upon death
#define DEL_ON_DEATH (1<<0)
/// Rotate mob 180 degrees while it is dead
#define FLIP_ON_DEATH (1<<1)
/// Mob remains dense while dead
#define REMAIN_DENSE_WHILE_DEAD (1<<2)
/// Mob can be set on fire
#define FLAMMABLE_MOB (1<<3)
/// Mob is immune to getting wet
#define IMMUNE_TO_GETTING_WET (1<<4)

///hunger cooldown for basic mobs
#define EAT_FOOD_COOLDOWN 45 SECONDS

///Delay between trying to update target selection
#define BASIC_MOB_FIND_TARGET_RATE 1 SECONDS

///Time between idle behavior execution
#define IDLE_BEHAVIOR_RATE 1.5 SECONDS
