@tool
extends EditorInspectorPlugin

func _can_handle(object: Object) -> bool:
    return object is AnimationPlayer


func _parse_begin(object: Object) -> void:
    var btn := Button.new()
    btn.text = "🔧 Merge Duplicate Tracks"
    btn.pressed.connect(_on_fixup.bind(object))
    add_custom_control(btn)


func _on_fixup(player: AnimationPlayer) -> void:
    var root: Node = player.get_node(player.root_node)
    var count := 0

    # we want to do this in one big undo/redo block
    var undo_redo := EditorInterface.get_editor_undo_redo()
    undo_redo.create_action("[godot-workarounds]: merge animation tracks")

    for anim_name in player.get_animation_list():
        # Tracking which NodePath's we've seen, and which track index they sit
        # at.  If we see a duplicate NodePath, we'll copy all of the keyframes
        # from any later track to the first track we see with the same
        # NodePath.
        var seen: Dictionary[NodePath, int] = { }

        # This is the list of animation tracks we need to merge [dest, src].
        # We split this out because we need to undo & redo in specific orders
        # because both actions change the indexing of other tracks on the
        # animation.
        var merge_list: Array = []

        # the actual animation
        var anim: Animation = player.get_animation(anim_name)

        # Walk through the animation tracks
        for from_idx in range(0, anim.get_track_count()):
            # Look up the track path in our seen list
            var from_track: NodePath = anim.track_get_path(from_idx)
            var to_idx = seen.get(from_track, -1)
            if to_idx == -1:
                # Not seen, this is our first track for the path, so we save
                # its track index as the destination for any later duplicate
                # paths
                seen[from_track] = from_idx
                continue

            # Queue this track onto the list to be merged.  We store these in
            merge_list.push_back([to_idx, from_idx])

            print(
                anim_name,
                " ",
                from_track,
                ": merging keyframes from track ",
                from_idx,
                " to ",
                to_idx,
            )

        # Now that we know which tracks need to change for this Animation,
        # we'll create undo/redo actions.

        # To create the redo list, we need to go in order from the highest
        # track number to the lowest.  This is because deleting a lower track
        # number will shift all the other track numbers down.
        for i in range(merge_list.size() - 1, -1, -1):
            var to_idx = merge_list[i][0]
            var from_idx = merge_list[i][1]

            # Merge the keys into the TO track, then remove the FROM track
            undo_redo.add_do_method(
                self,
                "_merge_keys",
                anim,
                to_idx,
                _capture_keys(anim, from_idx),
            )
            undo_redo.add_do_method(anim, "remove_track", from_idx)

        # Go from the lowest track number to the highest to create the UNDO list
        for i in range(0, merge_list.size()):
            var to_idx = merge_list[i][0]
            var from_idx = merge_list[i][1]

            # For the undo action, we want to restore the original frames in the
            # TO track, then create the FROM track, and restore it's tracks also
            undo_redo.add_undo_method(
                self,
                "_replace_keys",
                anim,
                to_idx,
                _capture_keys(anim, to_idx),
            )
            undo_redo.add_undo_method(
                anim,
                "add_track",
                anim.track_get_type(from_idx),
                from_idx,
            )
            undo_redo.add_undo_method(
                anim,
                "track_set_path",
                from_idx,
                anim.track_get_path(from_idx),
            )
            undo_redo.add_undo_method(
                self,
                "_merge_keys",
                anim,
                from_idx,
                _capture_keys(anim, from_idx),
            )

    # Now that we've gone through all of the animations, let's commit the
    # undo/redo action.
    undo_redo.commit_action()


## Grab all of the keyframes, times and transitions from a animation track
func _capture_keys(anim: Animation, track: int) -> Array[Dictionary]:
    var keys: Array[Dictionary] = []
    for i in range(0, anim.track_get_key_count(track)):
        keys.append(
            {
                time = anim.track_get_key_time(track, i),
                value = anim.track_get_key_value(track, i),
                trans = anim.track_get_key_transition(track, i),
            },
        )
    return keys


## Merge the supplied keys into the specified animation track
func _merge_keys(anim: Animation, track: int, keys: Array[Dictionary]) -> void:
    for k in keys:
        anim.track_insert_key(track, k.time, k.value, k.trans)


## Replace all keys in the specified track with the supplied keys
func _replace_keys(anim: Animation, track: int, keys: Array[Dictionary]) -> void:
    for i in anim.track_get_key_count(track):
        anim.track_remove_key(track, 0) # always remove index 0
    _merge_keys(anim, track, keys)
