@echo off
cd /d "%~dp0"
start "" "%~dp0..\Godot_v4.7.2-stable_win64.exe" --editor --path "%~dp0." "res://Game/Scenes/Battle/BattleScreen.tscn"
