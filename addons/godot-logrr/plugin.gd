@tool
extends EditorPlugin

## RichTextLabel that holds the output
var _output_panel: RichTextLabel

## EditorDebuggerTree that holds the remote scene tree
var _editor_debugger_tree: Tree

## SceneTreeDock in the editor; used to look up the scene tree editors
var _scene_tree_dock: Node


func _enable_plugin() -> void:
    # Add autoloads here.
    pass


func _disable_plugin() -> void:
    # Remove autoloads here.
    pass


func _enter_tree() -> void:
    # Find the rich text label in the editor log that contains the output
    _output_panel = _find_output_panel()
    if not _output_panel:
        push_error('Logrr: Failed to find EditorLog output panel during init')
        return

    # find the scene tree dock
    _scene_tree_dock = _find_scene_tree_dock()
    if not _scene_tree_dock:
        push_error('Logrr: Failed to find SceneTreeDock during init')
        return

    # connect those signals we're interested in
    _output_panel.meta_clicked.connect(_on_output_panel_meta_clicked)


func _exit_tree() -> void:
    if not _output_panel:
        return

    _output_panel.meta_clicked.disconnect(_on_output_panel_meta_clicked)


func _on_output_panel_meta_clicked(meta: String) -> void:
    # only allow json
    if not meta.begins_with('{'):
        return

    var data: Dictionary = JSON.parse_string(meta)

    var type = data.get('type')

    # Open source files in the editor
    if type == 'source':
        EditorInterface.edit_script(load(data['file']), data['line'])
        # XXX may need to switch to editor when not using external editor

    # open remote nodes in the inspector
    elif type == 'node':
        # If they're holding ctrl/cmd, inspect the remote instance
        var remote: bool = Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)
        if remote and !get_editor_interface().is_playing_scene():
            push_warning('Logrr: scene not running; cannot inspect remote node')
            return

        # find the appropriate tree instance
        var tree: Tree = _find_scene_tree(remote)
        if not tree:
            push_warning(
                'Logrr: Failed to find ',
                'remote' if remote else 'local',
                ' scene tree',
            )
            return

        # if we want to find it in the local scene tree, we need to strip the
        # leading `/root` from the path
        var path = data['path']
        if !remote:
            path = path.substr(5)

        # try to walk the path to the node
        var item = _tree_lookup_path(tree, path)
        if item:
            tree.set_selected(item, 0)
        else:
            push_warning(
                'Logrr: ',
                'remote' if remote else 'local',
                ' path not found: ',
                data['path'],
            )

    # log unsupported url types
    else:
        push_warning('Logrr: unsupported meta url ', data)


## find the EditorLog output panel in the editor scene tree
func _find_output_panel() -> RichTextLabel:
    # find the EditorLog
    var editor_log = get_tree().root.find_children('*', 'EditorLog', true, false)
    if not editor_log:
        return null
    editor_log = editor_log[0]

    # Find the rich text label in the editor log that contains the output
    return editor_log.find_child('*RichTextLabel*', true, false)


## Find the SceneTreeDock node in the editor ui
func _find_scene_tree_dock() -> Node:
    var nodes = get_tree().root.find_children('*', 'SceneTreeDock', true, false)
    if nodes:
        return nodes[0]

    return null


## find either the local or remote scene tree editor
func _find_scene_tree(remote: bool = false) -> Tree:
    if remote:
        var nodes = _scene_tree_dock.find_children(
            '*',
            'EditorDebuggerTree',
            false,
            false,
        )
        if nodes:
            return nodes[0]
    else:
        var nodes = _scene_tree_dock.find_children(
            '*',
            'SceneTreeEditor',
            true,
            false,
        )
        if nodes:
            return nodes[0].get_child(0)
    return null


## Find the TreeItem within the Tree at the given path
func _tree_lookup_path(tree: Tree, path: String) -> Variant:
    var segments = path.split('/', false)
    var item: TreeItem = tree.get_root()
    if not item:
        return null

    # check that the root entry matches
    if item.get_text(0) != segments[0]:
        return null

    # now traverse the tree matching our path segments
    for i in range(1, segments.size()):
        var segment = segments[i]
        item = _find_tree_item_child(item, segment)
        if not item:
            return null
    return item


## Given a TreeItem, find child TreeItem with the given name
func _find_tree_item_child(parent: TreeItem, name: String) -> TreeItem:
    for child in parent.get_children():
        if child.get_text(0) == name:
            return child
    return null
