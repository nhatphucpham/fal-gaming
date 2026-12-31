extends SceneTree

# Headless test that every weapon has its clips when the classes load in the
# order Tools/film_maker.gd brings them in, which is another one than the
# app's: the torch's were once missing from films made that way. It loads
# that script first, and names nothing of the rig as a type,
# which would load first.

const MAKER: String = "res://Tools/film_maker.gd"
const LOOK: String = "res://Scenes/SideRig/side_look.gd"
const WEAPON: String = "res://Scenes/SideRig/side_weapon.gd"
const CLIPS: String = "res://Scenes/SideRig/side_clips.gd"


func _initialize() -> void:
	var maker: GDScript = load(MAKER)
	assert(maker != null, "Load order test: no %s" % MAKER)
	var weapons: Dictionary = (load(LOOK) as GDScript).get_script_constant_map()["Weapon"]
	var clip_book: GDScript = load(CLIPS)
	var ok := true
	for weapon_name: String in weapons:
		var weapon: Object = (load(WEAPON) as GDScript).call(&"get_weapon", weapons[weapon_name])
		var clips: Dictionary = weapon.get(&"clips")
		for action_id: StringName in clips:
			if not clip_book.call(&"has_clip", clips[action_id]):
				push_error("Load order test: %s has no %s for %s" % [weapon_name, clips[action_id], action_id])
				ok = false
	if ok:
		print("Load order test passed")
	quit(0 if ok else 1)
