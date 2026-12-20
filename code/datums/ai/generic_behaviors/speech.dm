///Random speech behavior, for speech thats random
/datum/bt_node/ai_behavior/random_speech
	time_between_perform = 1 SECONDS
	/// Chance that the mob will speak.
	var/speech_chance = 1
	/// Hearable emotes (e.g. "barks.")  played with sound if sound list is populated.
	var/list/emote_hear
	/// Visible-only emotes (e.g. "wags tail.")  no sound.
	var/list/emote_see
	/// Spoken lines.
	var/list/speak
	/// Sound files to play alongside emote_hear or speak lines.
	var/list/sound

/datum/bt_node/ai_behavior/random_speech/perform(seconds_per_tick, datum/ai_controller/controller)
	if(!prob(speech_chance))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/audible = length(emote_hear)
	var/visible = length(emote_see)
	var/spoken = length(speak)
	var/total = audible + visible + spoken
	if(!total)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/mob/living/pawn = controller.pawn
	if(!istype(pawn))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/roll = rand(1, total)

	if(roll <= audible)
		pawn.manual_emote(pick(emote_hear))
		if(length(sound))
			playsound(pawn, pick(sound), 80, vary = TRUE, pressure_affected = TRUE, ignore_walls = FALSE)
	else if(roll <= audible + visible)
		pawn.manual_emote(pick(emote_see))
	else
		INVOKE_ASYNC(src, PROC_REF(speak), pawn, controller)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED

/datum/bt_node/ai_behavior/random_speech/proc/speak(mob/living/pawn, datum/ai_controller/controller)
	pawn.say(pick(speak), forced = "AI Controller")
	if(length(sound))
		playsound(pawn, pick(sound), 80, vary = TRUE)

/datum/bt_node/ai_behavior/random_speech/mothroach
	speech_chance = 2
	emote_hear = list("flutters.", "flaps its wings.", "flaps its wings aggressively!")

/datum/bt_node/ai_behavior/random_speech/mouse
	speech_chance = 1
	speak = list("Squeak!", "SQUEAK!", "Squeak?")
	sound = list('sound/mobs/non-humanoids/mouse/mousesqueek.ogg')
	emote_hear = list("squeaks.")
	emote_see = list("runs in a circle.", "shakes.")

/datum/bt_node/ai_behavior/random_speech/lizard
	speech_chance = 3
	emote_hear = list("stamps around some.", "hisses a bit.")
	emote_see = list("blehs.", "tilts head.", "does a spin.")

/datum/bt_node/ai_behavior/random_speech/garden_gnome
	speech_chance = 5
	speak = list("Gnot a gnelf!", "Gnot a gnoblin!", "Howdy chum!")
	emote_hear = list("snores.", "burps.")
	emote_see = list("blinks.")

/datum/bt_node/ai_behavior/random_speech/fox
	speech_chance = 1
	speak = list("Ack-Ack", "Ack-Ack-Ack-Ackawoooo", "Geckers", "Awoo", "Tchoff")
	emote_hear = list("howls.", "barks.", "screams.")
	emote_see = list("shakes their head.", "shivers.")

/datum/bt_node/ai_behavior/random_speech/crab
	speech_chance = 1
	sound = list('sound/mobs/non-humanoids/crab/claw_click.ogg')
	emote_hear = list("clicks.", "clacks.")

/datum/bt_node/ai_behavior/random_speech/penguin
	speech_chance = 5
	speak = list("Gah Gah!", "NOOT NOOT!", "NOOT!", "Noot", "noot", "Prah!", "Grah!")
	emote_hear = list("squawks", "gakkers")

/datum/bt_node/ai_behavior/random_speech/penguin/baby
	speak = list("gah", "noot noot", "noot!", "noot", "squeee!", "noo!")

/datum/bt_node/ai_behavior/random_speech/cats
	speech_chance = 10
	sound = list(/datum/sound_effect/assoc/cat_meow)
	emote_hear = list("meows.")

///Speech behavior that reads from a blackboard to pick what to say. Useful for things with dynamic speech behaviors
/datum/bt_node/ai_behavior/random_speech_blackboard

/datum/bt_node/ai_behavior/random_speech_blackboard/perform(seconds_per_tick, datum/ai_controller/controller)
	var/list/speech_lines = controller.blackboard[BB_BASIC_MOB_SPEAK_LINES]
	if(isnull(speech_lines))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/speech_chance = speech_lines[BB_SPEAK_CHANCE] || 1
	if(!prob(speech_chance))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/list/emote_hear = speech_lines[BB_EMOTE_HEAR] || list()
	var/list/emote_see  = speech_lines[BB_EMOTE_SEE]  || list()
	var/list/speak      = speech_lines[BB_EMOTE_SAY]  || list()
	var/list/sounds     = speech_lines[BB_EMOTE_SOUND] || list()

	var/total = length(emote_hear) + length(emote_see) + length(speak)
	if(!total)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/mob/living/pawn = controller.pawn
	if(!istype(pawn))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/sound_to_play = length(sounds) ? pick(sounds) : null
	var/roll = rand(1, total)

	if(roll <= length(emote_hear))
		pawn.manual_emote(pick(emote_hear))
		if(sound_to_play)
			playsound(pawn, sound_to_play, 80, vary = TRUE, pressure_affected = TRUE, ignore_walls = FALSE)
	else if(roll <= length(emote_hear) + length(emote_see))
		pawn.manual_emote(pick(emote_see))
	else
		INVOKE_ASYNC(pawn, TYPE_PROC_REF(/atom/movable, say), pick(speak), forced = "AI Controller")
		if(sound_to_play)
			playsound(pawn, sound_to_play, 80, vary = TRUE)

	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
