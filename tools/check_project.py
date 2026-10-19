from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
project = (root / "project.godot").read_text(encoding="utf-8")
scene = (root / "scenes/main.tscn").read_text(encoding="utf-8")
script = (root / "scripts/main.gd").read_text(encoding="utf-8")
assert 'run/main_scene="res://scenes/main.tscn"' in project
assert 'res://scripts/main.gd' in scene
assert 'extends Control' in script
assert 'GLTFDocument.new()' in script
assert 'export_button.disabled = true' in script
assert script.count('" - survivor_') == 0
print("Static project checks passed (not a Godot runtime test)")
