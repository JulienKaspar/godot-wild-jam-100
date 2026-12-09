import bpy
import os
import json
from bpy_extras.object_utils import AddObjectHelper

bl_info = {
    "name": "Render Selected GP Frames",
    "blender": (5, 3, 0),
    "location": "Topbar > Render",
    "category": "Render",
}


def replace_and_render_frames(self, context):
    
    def is_object_valid(obj):
        if obj.type not in ('GPENCIL', 'GREASEPENCIL'): return False
        return True
    
    def render_specific_player_layers(player):
        for obj in selected_objects:
            if obj.type not in ('GPENCIL', 'GREASEPENCIL'): return
            for group in obj.data.layer_groups:
                if group.name == player:
                    obj.data.layer_groups[group.name].hide = False
                else: 
                    obj.data.layer_groups[group.name].hide = True

        for frame in selected_keys:
            new_path = original_path.replace("_###", "_" + player + "_###")
            new_path = new_path.replace("###", str(frame).zfill(3))
            bpy.context.scene.frame_set(frame)

            bpy.context.scene.render.filepath = new_path
            bpy.ops.render.render(write_still=True)

    def get_valid_objects():
        selected = []
        for obj in bpy.context.scene.objects:
            if not is_object_valid(obj): continue
            if is_object_in_disabled_render_collection(obj): continue
            selected.append(obj)
        return selected

    def get_keys_in_frame_range():
        # Find grease pencil keyframes in the playrange
        ctrl_points = set()
        has_p1_layer_collection = False
        has_p2_layer_collection = False
        for obj in selected_objects:
            if obj.type not in ('GPENCIL', 'GREASEPENCIL'): return
            for layer in obj.data.layers:
                for frame in layer.frames:
                    if frame.frame_number >= bpy.context.scene.frame_start and frame.frame_number <= bpy.context.scene.frame_end:
                        ctrl_points.add(frame.frame_number)
            for group in obj.data.layer_groups:
                if group.name == "p1":
                    has_p1_layer_collection = True
                if group.name == "p2":
                    has_p2_layer_collection = True

        keys = set(ctrl_points) # Remove duplicates
        keys = sorted(keys) # Sort numbers
        return keys

    if bpy.context.scene.render.filepath == "":
        self.report({"ERROR"}, "No Output Path was found. (Make sure the correct Scene is used)")
        return {"CANCELLED"}
    
    # selected_objects = [ o for o in bpy.context.scene.objects if o.select_get() and is_object_valid(o)]
    selected_objects = get_valid_objects()
    selected_keys = get_keys_in_frame_range()

    # Find grease pencil keyframes in the playrange
    has_p1_layer_collection = False
    has_p2_layer_collection = False
    for obj in selected_objects:
        if obj.type not in ('GPENCIL', 'GREASEPENCIL'): return
        for group in obj.data.layer_groups:
            if group.name == "p1":
                has_p1_layer_collection = True
            if group.name == "p2":
                has_p2_layer_collection = True

    # Save Context
    original_frame = bpy.context.scene.frame_current
    original_path = bpy.context.scene.render.filepath

    # Find and delete files of the same name
    path_absolute = os.path.realpath(bpy.path.abspath(original_path)) 
    path_without_file_name = os.path.dirname(path_absolute)

    if not "_###" in path_absolute:
        self.report({"ERROR"}, "The Output Path is missing the file name with '_###'!")
        return {"CANCELLED"}

    frame_name = os.path.basename(path_absolute)
    key_name = frame_name.replace("_###.png", "")
    key_name = frame_name.replace("_###", "")

    if key_name == "":
        self.report({"ERROR"}, "No file name defined in the Output Path!")
        return {"CANCELLED"}
    if "_p1" in key_name or "_p2" in key_name:
        self.report({"ERROR"}, "The Output Path already contains the player suffix. Remove '_p1' or '_p2'!")
        return {"CANCELLED"}

    for file in os.scandir(path_without_file_name):
        if key_name in file.name:
            os.remove(path_without_file_name + "/" + file.name)
            print("Found matching file and deleted " + file.name)
    
    if has_p1_layer_collection and has_p2_layer_collection:
        # Render player specific frames
        render_specific_player_layers("p1")
        render_specific_player_layers("p2")
    else:
        # Render generic frames
        for frame in selected_keys:
            new_path = original_path.replace("###", str(frame).zfill(3))
            bpy.context.scene.frame_set(frame)
            bpy.context.scene.render.filepath = new_path
            bpy.ops.render.render(write_still=True)

    # Restore context
    bpy.context.scene.frame_set(original_frame)
    bpy.context.scene.render.filepath = original_path

    # Export additional metadata
    metadata = {
        "fps" : bpy.context.scene.render.fps,
        "frame_start" : bpy.context.scene.frame_start,
        "frame_end" : bpy.context.scene.frame_end,
    }
    json_filepath = path_without_file_name + "/metadata.json"
    
    with open(json_filepath, "w", encoding="utf-8") as file:
        json.dump(metadata, file, indent=4)

    self.report({"INFO"}, "Rendering Successful")
    return {'FINISHED'}


def is_object_in_disabled_render_collection(obj, view_layer=None):
    # Checks if an object is inside a collection that prevents it from rendering.
    # Considers both .hide_render (Camera icon) and .exclude (Checkbox icon).

    if view_layer is None:
        view_layer = bpy.context.view_layer
        
    # Helper function to map all view layer collections by name for easy lookup
    def map_layer_collections(layer_col, mapping):
        mapping[layer_col.name] = layer_col
        for child in layer_col.children:
            map_layer_collections(child, mapping)

    def get_parent_collection(child_collection):
        # Finds and returns the parent collection of a given collection.
        # Returns None if the collection is at the Scene's Master root level.

        for col in bpy.data.collections:
            if child_collection.name in col.children:
                return col
        return None
    
    def is_collection_render_disabled(collection):
        if collection.hide_render:
            print(f"Disabled: '{collection.name}' has global render hidden (Camera icon off).")
            return True
        return False

    def loop_parent_collections(collection):
        print("Checking collection: " + str(collection.name))
        if is_collection_render_disabled(collection):
            return True
        
        parent_collection = get_parent_collection(collection)
        if not parent_collection: 
            return False

        if loop_parent_collections(parent_collection):
            return True

    layer_mapping = {}
    map_layer_collections(view_layer.layer_collection, layer_mapping)

    # Check every collection the object belongs to
    print(obj.users_collection)
    for collection in obj.users_collection:
        # 1. Check Global Render Hide (The Camera Icon)
        if loop_parent_collections(collection):
            return True
            
        # 2. Check View Layer Exclusion (The Checkbox Icon)
        layer_col = layer_mapping.get(collection.name)
        if layer_col and layer_col.exclude:
            print(f"Disabled: '{collection.name}' is excluded from this View Layer (Checkbox off).")
            return True
            
    return False




# ExportHelper is a helper class, defines filename and
# invoke() function which calls the file selector.
from bpy_extras.io_utils import ExportHelper
from bpy.props import StringProperty, BoolProperty, EnumProperty
from bpy.types import Operator


class RenderGpFrames(Operator):
    # This appears in the tooltip of the operator and in the generated docs
    bl_idname = "render.selected_gp_frames" 
    bl_label = "Export Selected GP Keyframes to the Output Path. Also replaces all images matching the naming of the output path & file."

    def execute(self, context):
        return replace_and_render_frames(self, context)


# Only needed if you want to add into a dynamic menu
def menu_func_export(self, context):
    self.layout.operator(RenderGpFrames.bl_idname, text="Render/Replace Selected GP Frames")


# Register and add to the "file selector" menu (required to use F3 search "Text Export Operator" for quick access).
def register():
    bpy.utils.register_class(RenderGpFrames)
    bpy.types.TOPBAR_MT_render.append(menu_func_export)


def unregister():
    bpy.utils.unregister_class(RenderGpFrames)
    bpy.types.TOPBAR_MT_render.remove(menu_func_export)


if __name__ == "__main__":
    register()

    # Test call.
    bpy.ops.export_test.some_data('INVOKE_DEFAULT')
