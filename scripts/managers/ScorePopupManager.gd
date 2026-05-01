extends Node

var popup_scene = preload("res://scripts/ui/ScorePopup.gd")

func show_score(score: int, position: Vector2, color: Color = Color.YELLOW):
	var popup = Label.new()
	popup.set_script(preload("res://scripts/ui/ScorePopup.gd"))
	popup.setup(score, position, color)
	get_tree().root.add_child(popup)
