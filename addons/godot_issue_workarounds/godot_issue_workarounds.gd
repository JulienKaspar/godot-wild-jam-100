@tool
extends EditorPlugin

class_name GodotIssueWorkarounds

# This addon hooks into the editor state and provides work-arounds for known
# issues that occur on Godot 4.7 currently.

func _enable_plugin() -> void:
    # Add autoloads here.
    pass


func _disable_plugin() -> void:
    # Remove autoloads here.
    pass

## Inspector plugin for AnimationPlayer
var _animation_player_inspector_plugin: EditorInspectorPlugin


func _enter_tree() -> void:
    # connect to history changes to perform animation track path fixup
    var undo := EditorInterface.get_editor_undo_redo()
    undo.history_changed.connect(_fixup_animation_players)
    undo.version_changed.connect(_fixup_animation_players)

    # Add the AnimationPlayer inspector button to merge tracks
    _animation_player_inspector_plugin = preload(
        "animation_player_inspector_plugin.gd"
    ).new()
    add_inspector_plugin(_animation_player_inspector_plugin)


func _exit_tree() -> void:
    remove_inspector_plugin(_animation_player_inspector_plugin)
    var undo := EditorInterface.get_editor_undo_redo()
    undo.history_changed.disconnect(_fixup_animation_players)
    undo.version_changed.disconnect(_fixup_animation_players)


static func log_fix(issue: int, ...msg) -> void:
    print_rich(
        "[[color=white]godot-workaround[/color]]: ",
        str.callv(msg),
        " ",
        godot_issue(issue),
    )


static func godot_issue(issue: int) -> String:
    var f := (
        "(" +
        "[color=#478cbf]" +
        "[url=https://github.com/godotengine/godot/issues/{issue}]" +
        "godot#{issue}" +
        "[/url]" +
        "[/color]" +
        ")"
    )
    return f.format({ "issue": issue })


func _fixup_animation_players() -> void:
    var queue: Array[Node] = [EditorInterface.get_edited_scene_root()]
    while !queue.is_empty():
        var node: Node = queue.pop_front()
        if not node:
            continue
        queue += node.get_children()
        if node is AnimationPlayer:
            _fixup_animation_tracks(node)


func _fixup_animation_tracks(player: AnimationPlayer) -> void:
    var root: Node = player.get_node(player.root_node)
    var count := 0
    for anim_name in player.get_animation_list():
        var anim: Animation = player.get_animation(anim_name)
        for track_idx in anim.get_track_count():
            var track_path: NodePath = anim.track_get_path(track_idx)
            var track_node := root.get_node(track_path)
            if track_node == null:
                continue

            var names := root.get_path_to(track_node, true).get_concatenated_names()
            var subnames := track_path.get_concatenated_subnames()
            var fixed_path := NodePath(names + ":" + subnames)
            if fixed_path == track_path:
                continue
            count += 1
            print(
                anim_name + "[" + str(track_idx) + "]: ",
                track_path,
                " -> ",
                fixed_path,
            )
            anim.track_set_path(track_idx, fixed_path)

    if count > 0:
        log_fix(
            101507,
            "patched ",
            count,
            " AnimationPlayer track paths on ",
            player.get_name(),
        )
