@tool
class_name Logrr
extends Node

## Name of the meta variable used to store Node logging level
const META_PROP_LEVEL: StringName = &'_logrr_level'

## Name of the meta variable used to store scope levels on a Node
const META_PROP_SCOPES: StringName = &'_logrr_scope'

## Number of bits taken by the level
const _LEVEL_BITS = 3

## Bitmask for extracting the logging level from an int
const _LEVEL_MASK = (1 << _LEVEL_BITS) - 1

## Reserved generation value to mark the generation as invalid
const _GEN_INVALID = 2 ** (64 - _LEVEL_BITS) - 1

## Level value used to denote it is invalid, and uses ancestor level
const _INVALID_LEVEL = _GEN_INVALID << _LEVEL_BITS

## logging levels
enum Level {
    TRACE = 0,
    DEBUG,
    INFO,
    WARN,
    ERROR,
    FATAL,
}

## mapping of levels to what they should be printed as in the log
var _level_str: Array[StringName] = [
    '[color=grey]T[/color]',
    'D',
    '[color=white]I[/color]',
    '[color=yellow]W[/color]',
    '[color=red]E[/color]',
    '[bgcolor=red][color=black]F[/color][/bgcolor]',
]


## reference to a logging scope under a node
class ScopeRef:
    var obj: Object
    var path: StringName


## reference to an object, to be formatted as a link when written to the log
class ObjectRef:
    var obj: Object


    func _init(value: Object):
        obj = value


    func _to_string() -> String:
        if obj == null:
            return &'<null>'
        var type = _get_type_name(obj)
        var id = obj.get_instance_id()
        var label = obj.get(&'name')
        if not label:
            label = id

        if Engine.is_editor_hint():
            return str(type, '(', id, ')')

        var url
        var hint
        if obj is Node and obj.is_inside_tree():
            var path = obj.get_path()
            url = str('{"type":"node", "path":"', path, '"}')
            hint = path
        else:
            url = str('{"type":"object", "id":"', id, '"}')
            hint = id

        return str(
            type,
            '(',
            '[url=',
            url,
            ']',
            '[hint="',
            hint,
            '"]',
            '[color=dark_cyan]',
            id,
            '[/color]',
            '[/hint]',
            '[/url]',
            ')',
        )


    ## Get the type name for a variable
    func _get_type_name(obj: Variant):
        if typeof(obj) != TYPE_OBJECT:
            return type_string(typeof(obj))
        if obj == null:
            return &'null'
        var script: Script = obj.get_script()
        if script:
            var global_name = script.get_global_name()
            if global_name != &'':
                return global_name
            return script.resource_path.get_file()

        return obj.get_class()

## Generation counter.  Updated each time the level of a node/scope is changed.
## Used to inherit logging level from ancestors.
var _generation: int = 1

## Generation counter to allow for expiring aliases
var default_level := Logrr.Level.DEBUG


func _init() -> void:
    set_level(self, Logrr.Level.INFO)


## set the logging level for a specific context
func set_level(context: Variant, level: Logrr.Level):
    if context is Logrr.ScopeRef:
        var scopes := _get_scopes(context.obj)
        scopes[context.path] = level
    else:
        context.set_meta(META_PROP_LEVEL, level)

    info(context, 'set level ', Level.keys()[level])
    _inc_generation()


## clear the logging level for a specific context
func clear_level(context: Variant):
    if context is Logrr.ScopeRef:
        var scopes := _get_scopes(context.obj)
        scopes.erase(context.path)
    else:
        context.remove_meta(META_PROP_LEVEL)

    _inc_generation()


## get the logging level for a specific context
func get_level(context: Variant) -> Logrr.Level:
    # XXX perf option: cache gen/level in ScopeRef for hot paths
    if context is Logrr.ScopeRef:
        var scopes := _get_scopes(context.obj)
        var value = scopes.get(context.path, _INVALID_LEVEL)
        var gen = value >> _LEVEL_BITS
        if gen != 0 && gen != _generation:
            return _propagate_ancestor_level(context.path, context.obj, scopes)
        return value & _LEVEL_MASK
    else:
        var value = context.get_meta(META_PROP_LEVEL, _INVALID_LEVEL)
        var gen = value >> _LEVEL_BITS
        if gen != 0 && gen != _generation:
            # XXX support non-Node things here; allow us to set level on
            # things like CompositorEffect
            return _propagate_ancestor_level(&'', context, null)
        return value & _LEVEL_MASK


func trace(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.TRACE, args, false)


func debug(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.DEBUG, args, false)


func info(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.INFO, args, false)


func warn(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.WARN, args, false)


func error(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.ERROR, args, false)


func fatal(context: Variant, ...args) -> void:
    _write_log(context, Logrr.Level.FATAL, args, false)


func backtrace(context: Variant, level: Logrr.Level, ...args) -> void:
    _write_log(context, level, args, true)


## Get a reference to a logging scope
func scope(obj: Object, scope: StringName) -> Logrr.ScopeRef:
    var out = ScopeRef.new()
    out.obj = obj
    out.path = scope
    return out


## Get the human-readable name for any object, along with link and mouseover
## hints.
func obj(obj: Object) -> Logrr.ObjectRef:
    return ObjectRef.new(obj)


## get the scopes hash for a given node
func _get_scopes(obj: Object) -> Dictionary:
    var out = obj.get_meta(META_PROP_SCOPES, false)
    if out:
        return out

    out = { }
    obj.set_meta(META_PROP_SCOPES, out)
    return out


## increment the generation counter
func _inc_generation():
    _generation += 1
    if _generation >= _GEN_INVALID:
        _generation = 1
    debug(self, 'generation = ', _generation)


## Update the logging level for a scope/node that inherits its level from an
## ancestor.
func _propagate_ancestor_level(
        scope: StringName,
        object: Object,
        scopes: Variant,
) -> int:
    var parent_scopes = []
    var parent_nodes = []
    trace(
        self,
        'propagate levels ',
        obj(object),
        '.',
        scope,
        ': ',
        scopes,
    )

    var level = -1

    # handle scope first...
    if scopes != null:
        parent_scopes.push_back(scope)

        var segments = scope.split('.', false)
        for i in range(len(segments) - 1, 0, -1):
            var path = StringName('.'.join(segments.slice(0, i)))
            var value = scopes.get(path, _INVALID_LEVEL)
            var gen = value >> _LEVEL_BITS
            var l = value & _LEVEL_MASK
            if gen == 0 or gen == _generation:
                level = value & _LEVEL_MASK
                break

            parent_scopes.push_back(path)

    # if the scope didn't contain a valid level, traverse up the tree
    if level == -1:
        while object != null:
            var value = object.get_meta(META_PROP_LEVEL, _INVALID_LEVEL)
            var gen = value >> _LEVEL_BITS
            var l = value & _LEVEL_MASK
            if gen == 0 or gen == _generation:
                level = value & _LEVEL_MASK
                break
            parent_nodes.push_back(object)
            if object is Node:
                object = object.get_parent()
            else:
                object = null

    if level == -1:
        level = default_level

    var value = level | _generation << _LEVEL_BITS

    for n in parent_nodes:
        n.set_meta(META_PROP_LEVEL, value)
        trace(
            self,
            'propagate level ',
            obj(n),
            ': level ',
            level,
            ', value ',
            value,
        )
    for p in parent_scopes:
        scopes.set(p, value)
        trace(
            self,
            'propagate level ',
            obj(object),
            '.',
            p,
            ': level ',
            level,
            ', value ',
            value,
        )

    return level


## write output to the log
func _write_log(context, level: Logrr.Level, msg: Array, trace: bool) -> void:
    if get_level(context) > level:
        return
    var object: Object
    var scope: StringName
    if context is ScopeRef:
        object = context.obj
        scope = context.path
    else:
        object = context

    var now = Time.get_unix_time_from_system()
    var timestamp = Time.get_datetime_string_from_system()
    var msec = int(fmod(now, 1.0) * 1000)

    var file_line = &''
    var backtrace = Engine.capture_script_backtraces().get(0)
    if backtrace:
        var file = backtrace.get_frame_file(2)
        var line = backtrace.get_frame_line(2)
        var url = str('{"type":"source", "file":"', file, '", "line":', line, '}')
        # 4.6 should allow this URL to work
        file_line = '[url=%s]%s:%d[/url] %s() ' % [
            url,
            file.substr(6),
            line,
            backtrace.get_frame_function(2),
        ]

    var prefix = '%s.%03d [%s] %s%s%s: ' % [
        timestamp.substr(11, -1),
        msec,
        _level_str[level],
        file_line,
        obj(object),
        str('.', scope) if scope else &'',
    ]
    print_rich(str(prefix, str.callv(msg)))

    if not trace or not backtrace:
        return

    for i in range(0, backtrace.get_frame_count()):
        var file = backtrace.get_frame_file(i)
        var line = backtrace.get_frame_line(i)
        var url = str('{"type":"source", "file":"', file, '", "line":', line, '}')
        # 4.6 should allow this URL to work
        file_line = '  frame #%-2d [url=%s]%s:%d[/url] %s() ' % [
            i,
            url,
            file.substr(6),
            line,
            backtrace.get_frame_function(i),
        ]
        print_rich(str(prefix, file_line))
