extends Control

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
var preview_viewport: SubViewport
var model_container: Node3D
var pivot: Node3D
var survivor_selector: OptionButton
var loaded_model: Node3D


func _ready() -> void:
    _build_interface()
    _setup_file_dialog()


func _build_interface() -> void:
    var layout := HBoxContainer.new()
    layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout.add_theme_constant_override("separation", 16)
    add_child(layout)

    var sidebar := VBoxContainer.new()
    sidebar.custom_minimum_size = Vector2(330, 0)
    sidebar.add_theme_constant_override("separation", 14)
    layout.add_child(sidebar)

    var heading := Label.new()
    heading.text = "Kirin L4D2 Studio"
    heading.add_theme_font_size_override("font_size", 27)
    sidebar.add_child(heading)

    var version := Label.new()
    version.text = "Prototype v0.1 - GLB/glTF preview"
    sidebar.add_child(version)

    var import_button := Button.new()
    import_button.text = "Import karakter GLB / glTF"
    import_button.pressed.connect(_open_picker)
    sidebar.add_child(import_button)

    var survivor_label := Label.new()
    survivor_label.text = "Survivor yang mahu diganti"
    sidebar.add_child(survivor_label)

    survivor_selector = OptionButton.new()
    for survivor in SURVIVORS:
        survivor_selector.add_item(survivor)
    sidebar.add_child(survivor_selector)

    var notice := Label.new()
    notice.text = "Auto rigging, Source compiler dan integrasi Engine belum siap. Tiada VPK builder."
    notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    sidebar.add_child(notice)

    var export_button := Button.new()
    export_button.text = "Export ZIP (belum tersedia)"
    export_button.disabled = true
    sidebar.add_child(export_button)

    status_label = Label.new()
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.text = "Pilih fail GLB atau glTF untuk preview. Untuk Android, akses fail masih perlu diuji."
    sidebar.add_child(status_label)

    var preview_box := SubViewportContainer.new()
    preview_box.stretch = true
    preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
    preview_box.gui_input.connect(_on_preview_input)
    layout.add_child(preview_box)

    preview_viewport = SubViewport.new()
    preview_viewport.size = Vector2i(900, 700)
    preview_viewport.own_world_3d = true
    preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    preview_box.add_child(preview_viewport)

    var stage := Node3D.new()
    preview_viewport.add_child(stage)

    pivot = Node3D.new()
    pivot.position = Vector3(0, 1.0, 0)
    stage.add_child(pivot)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 0.4, 3.8)
    camera.current = true
    pivot.add_child(camera)
    camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)

    var sunlight := DirectionalLight3D.new()
    sunlight.rotation_degrees = Vector3(-40, 30, 0)
    sunlight.light_energy = 1.4
    stage.add_child(sunlight)

    var fill := OmniLight3D.new()
    fill.position = Vector3(-2, 3, 2)
    fill.light_energy = 0.6
    stage.add_child(fill)

    model_container = Node3D.new()
    stage.add_child(model_container)


func _setup_file_dialog() -> void:
    file_dialog = FileDialog.new()
    file_dialog.access = FileDialog.ACCESS_FILESYSTEM
    file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    file_dialog.title = "Import model glTF/GLB"
    file_dialog.filters = PackedStringArray(["*.glb, *.gltf ; glTF / GLB"])
    file_dialog.file_selected.connect(_on_file_selected)
    add_child(file_dialog)


func _open_picker() -> void:
    file_dialog.popup_centered_ratio(0.8)


func _on_file_selected(path: String) -> void:
    var document := GLTFDocument.new()
    var state := GLTFState.new()
    var error := document.append_from_file(path, state)
    if error != OK:
        status_label.text = "Import gagal (kod: %d). Cuba fail GLB/glTF lain." % error
        return

    var model := document.generate_scene(state)
    if model == null:
        status_label.text = "Fail berjaya dibaca tetapi scene 3D tidak dapat dijana."
        return

    if loaded_model != null:
        loaded_model.queue_free()
        model_container.remove_child(loaded_model)

    loaded_model = model
    model_container.add_child(loaded_model)
    pivot.rotation = Vector3.ZERO
    status_label.text = "Preview: " + path.get_file() + "\nSurvivor: " + SURVIVORS[survivor_selector.selected] + "\nBelum disesuaikan untuk L4D2."


func _on_preview_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        pivot.rotate_y(-event.relative.x * 0.01)
    elif event is InputEventScreenDrag:
        pivot.rotate_y(-event.relative.x * 0.01)
