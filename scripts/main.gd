extends Control

# v0.2: GLB/glTF inspection only. No L4D2 compiler, automatic rigging or ZIP export.
const SURVIVORS: Array[String] = [
    "Nick - survivor_gambler",
    "Ellis - survivor_mechanic",
    "Rochelle - survivor_producer",
    "Coach - survivor_coach",
    "Bill - survivor_namvet",
    "Zoey - survivor_teenangst",
    "Francis - survivor_biker",
    "Louis - survivor_manager"
]

var file_dialog: FileDialog
var status_label: Label
var diagnostics_label: Label
var survivor_selector: OptionButton
var preview_viewport: SubViewport
var pivot: Node3D
var camera: Camera3D
var model_container: Node3D
var loaded_model: Node3D
var current_filename := ""
var last_summary := ""


func _ready() -> void:
    _build_interface()
    _setup_file_dialog()


func _build_interface() -> void:
    var layout := VBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout.add_theme_constant_override("separation", 8)
    add_child(layout)

    var header := HBoxContainer.new()
    layout.add_child(header)

    var title := Label.new()
    title.text = "Kirin L4D2 Studio"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_font_size_override("font_size", 25)
    header.add_child(title)

    var version := Label.new()
    version.text = "v0.2 Preview"
    header.add_child(version)

    var preview_box := SubViewportContainer.new()
    preview_box.stretch = true
    preview_box.custom_minimum_size = Vector2(0, 280)
    preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
    preview_box.gui_input.connect(_on_preview_input)
    layout.add_child(preview_box)

    preview_viewport = SubViewport.new()
    preview_viewport.size = Vector2i(720, 650)
    preview_viewport.own_world_3d = true
    preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    preview_box.add_child(preview_viewport)

    var stage := Node3D.new()
    preview_viewport.add_child(stage)

    model_container = Node3D.new()
    stage.add_child(model_container)

    pivot = Node3D.new()
    stage.add_child(pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0.2, 3.5)
    camera.current = true
    pivot.add_child(camera)
    camera.look_at(Vector3.ZERO, Vector3.UP)

    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-40, 35, 0)
    sunlight.light_energy = 1.35
    stage.add_child(sunlight)

    var fill := OmniLight3D.new()
    fill.position = Vector3(-2, 3, 2)
    fill.light_energy = 0.6
    stage.add_child(fill)

    var toolbar := HBoxContainer.new()
    layout.add_child(toolbar)
    var import_button := Button.new()
    import_button.text = "Import GLB / glTF"
    import_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    import_button.pressed.connect(_open_picker)
    toolbar.add_child(import_button)

    var zoom_in := Button.new()
    zoom_in.text = "Zoom +"
    zoom_in.pressed.connect(func(): _zoom(0.8))
    toolbar.add_child(zoom_in)

    var zoom_out := Button.new()
    zoom_out.text = "Zoom -"
    zoom_out.pressed.connect(func(): _zoom(1.25))
    toolbar.add_child(zoom_out)

    var info_scroll := ScrollContainer.new()
    info_scroll.custom_minimum_size = Vector2(0, 300)
    info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    layout.add_child(info_scroll)

    var panel := VBoxContainer.new()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    panel.add_theme_constant_override("separation", 9)
    info_scroll.add_child(panel)

    var survivor_name := Label.new()
    survivor_name.text = "Survivor yang hendak diganti"
    panel.add_child(survivor_name)

    survivor_selector = OptionButton.new()
    for survivor in SURVIVORS:
        survivor_selector.add_item(survivor)
    survivor_selector.item_selected.connect(_on_survivor_selected)
    panel.add_child(survivor_selector)

    diagnostics_label = Label.new()
    diagnostics_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    diagnostics_label.text = "Belum ada model. Import GLB untuk lihat mesh dan tulang."
    panel.add_child(diagnostics_label)

    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.text = "Import GLB/glTF untuk preview. Akses fail Android perlu diuji."
    panel.add_child(status_label)

    var notice := Label.new()
    notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    notice.text = "Auto rigging, compiler Source dan Engine Android belum disambung. ZIP bukan VPK."
    panel.add_child(notice)

    var export_button := Button.new()
    export_button.text = "Export ZIP (belum tersedia)"
    export_button.disabled = true
    panel.add_child(export_button)


func _setup_file_dialog() -> void:
    file_dialog = FileDialog.new()
    file_dialog.access = FileDialog.ACCESS_FILESYSTEM
    file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    file_dialog.title = "Import model glTF/GLB"
    file_dialog.filters = PackedStringArray(["*.glb, *.gltf ; glTF / GLB"])
    file_dialog.file_selected.connect(_on_file_selected)
    add_child(file_dialog)


func _open_picker() -> void:
    file_dialog.popup_centered_ratio(0.9)


func _on_file_selected(path: String) -> void:
    var document := GLTFDocument.new()
    var state := GLTFState.new()
    var error := document.append_from_file(path, state)
    if error != OK:
        status_label.text = "Import gagal (kod %d). Cuba model GLB/glTF lain." % error
        return
    var scene := document.generate_scene(state)
    if scene == null:
        status_label.text = "Tidak dapat menjana scene 3D daripada fail."
        return

    if loaded_model != null:
        model_container.remove_child(loaded_model)
        loaded_model.queue_free()

    loaded_model = scene
    model_container.add_child(loaded_model)
    current_filename = path.get_file()
    _inspect_model()
    _on_survivor_selected(survivor_selector.selected)


func _inspect_model() -> void:
    if loaded_model == null:
        return
    var stats := {"mesh": 0, "surfaces": 0, "vertices": 0, "triangles": 0, "skeleton": 0, "bones": 0}
    var has_bounds := false
    var lowest := Vector3.ZERO
    var highest := Vector3.ZERO
    var pending: Array[Node] = [loaded_model]
    while not pending.is_empty():
        var node: Node = pending.pop_back()
        if node is Skeleton3D:
            stats["skeleton"] += 1
            stats["bones"] += (node as Skeleton3D).get_bone_count()
        if node is MeshInstance3D:
            var mesh_node := node as MeshInstance3D
            var mesh := mesh_node.mesh
            if mesh != null:
                stats["mesh"] += 1
                for s in range(mesh.get_surface_count()):
                    stats["surfaces"] += 1
                    var arrays := mesh.surface_get_arrays(s)
                    var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
                    var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
                    stats["vertices"] += vertices.size()
                    if mesh.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES:
                        stats["triangles"] += (indices.size() if not indices.is_empty() else vertices.size()) / 3

                var aabb := mesh_node.get_aabb()
                for x in [0.0, 1.0]:
                    for y in [0.0, 1.0]:
                        for z in [0.0, 1.0]:
                            var local := aabb.position + aabb.size * Vector3(x, y, z)
                            var world := mesh_node.global_transform * local
                            if not has_bounds:
                                lowest = world
                                highest = world
                                has_bounds = true
                            else:
                                lowest = lowest.min(world)
                                highest = highest.max(world)
        for child in node.get_children():
            pending.append(child)

    if has_bounds:
        var center: Vector3 = (lowest + highest) * 0.5
        var span: Vector3 = highest - lowest
        var longest: float = maxf(0.5, maxf(span.x, maxf(span.y, span.z)))
        pivot.position = center
        pivot.rotation = Vector3.ZERO
        camera.position = Vector3(0, 0, clampf(longest * 1.8, 1.3, 30.0))
        camera.look_at(pivot.global_position, Vector3.UP)

    last_summary = "Mesh: %d | Surface: %d | Vertices: %d | Segitiga: %d\nSkeleton: %d | Bones: %d" % [
        stats["mesh"], stats["surfaces"], stats["vertices"], stats["triangles"],
        stats["skeleton"], stats["bones"]]
    diagnostics_label.text = last_summary
    if stats["bones"] == 0:
        diagnostics_label.text += "\nModel tiada skeleton terbaca. Auto rigging belum tersedia."


func _on_survivor_selected(index: int) -> void:
    if loaded_model == null:
        return
    status_label.text = "Fail: " + current_filename + "\nTarget: " + SURVIVORS[index] + "\nStatus: Preview sahaja; belum siap untuk L4D2."


func _zoom(scale: float) -> void:
    camera.position.z = clampf(camera.position.z * scale, 0.4, 30.0)
    camera.look_at(pivot.global_position, Vector3.UP)


func _on_preview_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        pivot.rotate_y(-event.relative.x * 0.01)
    elif event is InputEventScreenDrag:
        pivot.rotate_y(-event.relative.x * 0.01)
    elif event is InputEventMouseButton and event.pressed:
        if event.button_index == MOUSE_BUTTON_WHEEL_UP:
            _zoom(0.85)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
            _zoom(1.15)
