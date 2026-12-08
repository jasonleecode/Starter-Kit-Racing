extends Node

const TRACK = preload("res://scenes/main.tscn")
const BIKE = preload("res://scenes/vehicle-motorcycle.tscn")
const SETTINGS_FILE = "user://racing_settings.cfg"
const VEHICLES = ["拉力皮卡", "越野摩托"]
const MONZA = preload("res://scripts/monza_course.gd")
const SHANGHAI = preload("res://scripts/shanghai_course.gd")
const COURSES = ["林地赛道", "四弯短环", "蒙扎长环", "上海国际"]
const LIME = Color("#d1fa56")
const INK = Color("#122124")

const Card = preload("res://scripts/selection_card.gd")
const CAR_PHOTOS = [preload("res://sprites/menu/truck.png"), preload("res://sprites/menu/bike.png")]
const TRACK_PHOTOS = [preload("res://sprites/menu/forest.png"), preload("res://sprites/menu/loop.png"), preload("res://sprites/menu/monza.png"), preload("res://sprites/menu/shanghai.png")]

enum Page { HOME, GRID, SETTINGS, RACING, PAUSE }

@onready var screen: Control = $Interface/Screen
@onready var column: VBoxContainer = $Interface/Screen/Column
@onready var help: Label = $Interface/Screen/Help

var page := Page.HOME
var race: Node3D
var vehicle_index := 0
var course_index := 0
var settings := ConfigFile.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	settings.load(SETTINGS_FILE)
	set_volume(clampf(settings.get_value("audio", "volume", 0.8), 0, 1))
	set_fullscreen(settings.get_value("display", "fullscreen", false))
	build_race(true)
	show_page(Page.HOME)

func build_race(preview: bool) -> void:
	if race:
		remove_child(race)
		race.queue_free()
	race = TRACK.instantiate()
	var vehicle: Vehicle = race.get_node("Vehicle")
	if vehicle_index == 1:
		var spawn := vehicle.transform
		vehicle.free()
		vehicle = BIKE.instantiate()
		vehicle.name = "Vehicle"
		vehicle.transform = spawn
		race.add_child(vehicle)
	race.get_node("View").target = vehicle
	if course_index == 1:
		build_short_course(race.get_node("GridMap"))
	elif course_index == 2:
		MONZA.build(race)
	elif course_index == 3:
		SHANGHAI.build(race)
	race.process_mode = Node.PROCESS_MODE_DISABLED if preview else Node.PROCESS_MODE_PAUSABLE
	if preview:
		vehicle.get_node("Sphere").freeze = true
		vehicle.get_node("Container/EngineSound").autoplay = false
	add_child(race)
	if preview:
		frame_vehicle()

# Square off the forest circuit's western chicane and shorten its north straight.
func build_short_course(grid: GridMap) -> void:
	var library := grid.mesh_library
	var grass := library.find_item_by_name("decoration-empty")
	var straight := library.find_item_by_name("track-straight")
	var corner := library.find_item_by_name("track-corner")
	for x in range(-3, 1):
		for z in range(-3, 3):
			var cell := Vector3i(x, 0, z)
			if library.get_item_name(grid.get_cell_item(cell)).begins_with("track-"):
				grid.set_cell_item(cell, grass)
	for z in range(-1, 2):
		grid.set_cell_item(Vector3i(-3, 0, z), straight)
		grid.set_cell_item(Vector3i(0, 0, z), straight)
	for x in range(-2, 0):
		for z in [-2, 2]:
			grid.set_cell_item(Vector3i(x, 0, z), straight, 16)
	grid.set_cell_item(Vector3i(-3, 0, -2), corner, 16)
	grid.set_cell_item(Vector3i(0, 0, -2), corner, 0)
	grid.set_cell_item(Vector3i(-3, 0, 2), corner, 10)
	grid.set_cell_item(Vector3i(0, 0, 2), corner, 22)
	grid.set_cell_item(Vector3i.ZERO, library.find_item_by_name("track-finish"))

func frame_vehicle() -> void:
	var camera: Camera3D = race.get_node("View/Camera")
	var center: Vector3 = race.get_node("Vehicle").global_position + Vector3.UP * 0.45
	camera.global_position = center + Vector3(3.1, 2.0, 4.0)
	camera.look_at(center)
	camera.h_offset = -1.3

func frame_course() -> void:
	var camera: Camera3D = race.get_node("View/Camera")
	if course_index == 3:
		camera.global_position = SHANGHAI.CENTER + Vector3(0, 515, 130)
		camera.far = 900
		camera.look_at(SHANGHAI.CENTER)
		camera.h_offset = -145
		return
	if course_index == 2:
		camera.global_position = MONZA.CENTER + Vector3(112, 318, 0)
		camera.far = 800
		camera.look_at(MONZA.CENTER)
		camera.h_offset = -77
		return
	var center := Vector3(-7.5, 0, 0)
	camera.global_position = center + Vector3(0, 70, 8)
	camera.far = 120
	camera.look_at(center)
	camera.h_offset = -13

func show_page(next: Page) -> void:
	page = next
	column.offset_right = 635 if page == Page.GRID else 475
	column.add_theme_constant_override("separation", 7 if page == Page.GRID else 12)
	for child in column.get_children():
		column.remove_child(child)
		child.queue_free()
	screen.visible = page != Page.RACING
	if not screen.visible:
		return
	help.text = "方向键 / 十字键  选择     Enter / A  确认     Esc / B  返回"
	match page:
		Page.HOME:
			title("STARTER KIT RACING", "林地拉力")
			button("开始游戏", show_page.bind(Page.GRID)).grab_focus()
			button("设置", show_page.bind(Page.SETTINGS))
			button("退出游戏", get_tree().quit)
		Page.GRID:
			title("RACE SETUP", "赛前准备")
			help.text = "← → 切换卡片     ↑ ↓ 切换项目     Enter / A 确认     Esc / B 返回"
			var cars := card_row("车辆", VEHICLES, CAR_PHOTOS, vehicle_index, select_vehicle, frame_vehicle)
			card_row("赛道", COURSES, TRACK_PHOTOS, course_index, select_course, frame_course)
			button("出发", start_race)
			button("返回", show_home)
			cars.get_child(vehicle_index).grab_focus()
		Page.SETTINGS:
			title("OPTIONS", "设置")
			var volume := HSlider.new()
			var level := label("", 20)
			volume.min_value = 0
			volume.max_value = 100
			volume.step = 5
			volume.value = roundf(settings.get_value("audio", "volume", 0.8) * 100)
			level.text = "主音量   %d%%" % volume.value
			volume.value_changed.connect(func(value: float):
				level.text = "主音量   %d%%" % value
				set_volume(value / 100.0)
				save_settings())
			column.add_child(volume)
			volume.custom_minimum_size.y = 34
			var display := CheckButton.new()
			display.text = "全屏显示"
			display.button_pressed = settings.get_value("display", "fullscreen", false)
			style_button(display)
			display.toggled.connect(func(enabled: bool):
				set_fullscreen(enabled)
				save_settings())
			button("返回", show_home)
			display.focus_previous = volume.get_path()
			volume.grab_focus()
		Page.PAUSE:
			title("PAUSED", "比赛暂停")
			help.text = "驾驶中切换视角：C / Y / △     Esc / B 继续驾驶"
			button("继续驾驶", resume_race).grab_focus()
			button("返回主菜单", leave_race)

func title(kicker: String, heading: String) -> void:
	label(kicker, 18).modulate = LIME
	var header := label(heading, 50 if page == Page.GRID else 64)
	header.add_theme_constant_override("outline_size", 1)
	header.add_theme_color_override("font_outline_color", Color.WHITE)

func label(caption: String, font_size: int) -> Label:
	var result := Label.new()
	result.text = caption
	result.add_theme_font_size_override("font_size", font_size)
	column.add_child(result)
	return result

func button(caption: String, action: Callable) -> Button:
	var result := Button.new()
	result.text = caption
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	style_button(result)
	result.pressed.connect(action)
	return result

func card_row(caption: String, names: Array, photos: Array, current: int, select: Callable, preview: Callable) -> HBoxContainer:
	label(caption, 18)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 15)
	column.add_child(row)
	for index in names.size():
		var card := Card.new(names[index], photos[index])
		row.add_child(card)
		card.set_selected(index == current)
		var activate := func():
			if card.selected:
				preview.call()
				return
			for other in row.get_children():
				if other.selected:
					var direction := signi(index - other.get_index())
					other.set_selected(false)
					card.set_selected(true, direction)
					break
			select.call(index)
		card.focus_entered.connect(activate)
		card.pressed.connect(activate)
	for index in names.size():
		var card := row.get_child(index) as Control
		card.focus_neighbor_left = card.get_path_to(row.get_child(posmod(index - 1, names.size())))
		card.focus_neighbor_right = card.get_path_to(row.get_child((index + 1) % names.size()))
	return row

func style_button(control: Button) -> void:
	control.custom_minimum_size.y = 56
	for state in ["normal", "hover", "pressed", "focus"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("#25383b") if state == "normal" else LIME
		box.content_margin_left = 20
		box.content_margin_right = 20
		control.add_theme_stylebox_override(state, box)
	for state in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		control.add_theme_color_override(state, INK)
	column.add_child(control)

func select_vehicle(index: int) -> void:
	vehicle_index = index
	build_race(true)

func select_course(index: int) -> void:
	course_index = index
	build_race(true)
	frame_course()

func set_volume(value: float) -> void:
	settings.set_value("audio", "volume", value)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), value)

func set_fullscreen(enabled: bool) -> void:
	settings.set_value("display", "fullscreen", enabled)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)

func save_settings() -> void:
	if settings.save(SETTINGS_FILE) != OK:
		push_warning("Could not save racing settings.")

func show_home() -> void:
	frame_vehicle()
	show_page(Page.HOME)

func start_race() -> void:
	build_race(false)
	show_page(Page.RACING)

func resume_race() -> void:
	get_tree().paused = false
	show_page(Page.RACING)

func leave_race() -> void:
	get_tree().paused = false
	build_race(true)
	show_home()

func _unhandled_input(event: InputEvent) -> void:
	var pause_pressed := event.is_action_pressed("pause_race")
	var back_pressed := page != Page.RACING and event.is_action_pressed("ui_cancel")
	if not (pause_pressed or back_pressed):
		return
	match page:
		Page.RACING:
			get_tree().paused = true
			show_page(Page.PAUSE)
		Page.PAUSE:
			resume_race()
		Page.GRID, Page.SETTINGS:
			show_home()
	get_viewport().set_input_as_handled()
