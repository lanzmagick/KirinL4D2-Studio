from pathlib import Path

root = Path(__file__).resolve().parents[1]
project = (root / "project.godot").read_text(encoding="utf-8")
scene = (root / "scenes/main.tscn").read_text(encoding="utf-8")
script = (root / "scripts/main.gd").read_text(encoding="utf-8")

assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'viewport_width=720' in project
assert 'viewport_height=1280' in project
assert 'res://scripts/main.gd' in scene
assert 'extends Control' in script
assert 'GLTFDocument.new()' in script
assert 'MeshInstance3D' in script and 'Skeleton3D' in script
assert 'get_bone_count()' in script and 'get_surface_count()' in script
assert 'export_button.disabled = true' in script
assert len([line for line in script.splitlines() if " - survivor_" in line]) == 8
print("Studio static checks passed (Godot runtime and Android APK NOT tested)")
