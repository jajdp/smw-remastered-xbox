extends Node
# Lo que Super Mario World Remastered necesita en la Xbox y no en un PC. Lo añade cambios_juego.py como un autoload más.
# Fuera de la consola no hace nada, salvo con «-- --como-en-xbox», para poder probarlo en el PC.
#   1. Contador de imágenes por segundo y velocidad, abajo a la izquierda; R3 lo quita y lo pone.
#   2. Los bloques y las monedas que no se ven dejan de dibujarse: en Star Road 1 hay 2.349, y con todos una Series S no llega a 60 FPS.
#   3. Volver a la partida: al salir a la pantalla de inicio la consola termina el juego sin dejarle guardar. Mientras se juega
#      se apunta por dónde va, aparte de la partida del jugador, y al abrirlo otra vez sigue ahí, en pausa.

const CARPETA := "user://xbox"
const RASTROS: Array[String] = [CARPETA + "/seguir-0.dat", CARPETA + "/seguir-1.dat"]
const INTENTOS := CARPETA + "/volviendo.txt"
const VERSION := 1
const LADO := 64.0          # tamaño de las celdas en que se reparten los bloques
const POCOS := 150          # con menos bloques que estos no merece la pena
const LETRA := preload("res://Resources/Fonts/Undead Pixel 8.ttf")

var aqui := false           # ¿estamos en la consola (o haciendo como si)?

# 1. contador
var rotulo: Label = null
var desde_us := 0
var imagenes := 0
var pasos := 0

# 2. bloques
var nivel_visto: Node = null
var espera_bloques := 0
var celdas := {}            # Vector2i -> Array de nodos
var a_la_vista := Rect2i()
var escondidos := {}        # nodo -> true: solo se vuelve a enseñar lo que se escondió aquí

# 3. volver
var sitio = null            # el último suelo firme que pisó el jugador en este nivel (Vector2) o null
var sitio_de: Node = null
var reloj := 0.0
var turno := 0
var tarea := -1
var ultimo_hash := 0
var hay_rastro := false
var volviendo := false


func _enter_tree() -> void:
	aqui = OS.has_feature("xbox") or OS.get_cmdline_user_args().has("--como-en-xbox")
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	# Aquí y no antes: el motor enciende las tres por su cuenta justo antes de _ready
	set_process(aqui)
	set_physics_process(aqui)
	set_process_input(aqui)
	if not aqui:
		return
	DirAccess.make_dir_recursive_absolute(CARPETA)
	pon_contador()
	# Solo para las pruebas: con «--» y «--piloto» en options.txt, ese guion maneja el juego
	if OS.get_cmdline_user_args().has("--piloto") and FileAccess.file_exists(CARPETA + "/piloto.gd"):
		add_child(load(CARPETA + "/piloto.gd").new())


# Al salir a la pantalla de inicio se pierde el foco, y al poco la consola termina el juego. No es que se haya cerrado solo: no cuenta
# como intento fallido de volver, y se apunta por dónde va sin esperar al siguiente segundo
func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_WINDOW_FOCUS_OUT and aqui and is_node_ready():
		if FileAccess.file_exists(INTENTOS):
			DirAccess.remove_absolute(INTENTOS)
		apunta()


func _process(delta: float) -> void:
	cuenta()
	mira_los_bloques()
	reloj += delta
	if reloj >= 1.0:
		reloj = 0.0
		apunta()


func _physics_process(_delta: float) -> void:
	mira_el_suelo()


# ------------------------------------------------------------------ 1. contador

func pon_contador() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 120
	rotulo = Label.new()
	var letra := LabelSettings.new()
	letra.font = LETRA
	letra.font_size = 8
	letra.outline_size = 3
	letra.outline_color = Color.BLACK
	rotulo.label_settings = letra
	rotulo.position = Vector2(8, 253)
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(rotulo)
	add_child(capa)


func cuenta() -> void:
	imagenes += 1
	var ahora := Time.get_ticks_usec()
	if desde_us == 0:
		desde_us = ahora
		imagenes = 0
		pasos = Engine.get_physics_frames()
		return
	var s := (ahora - desde_us) / 1000000.0
	if s < 1.0:
		return
	var velocidad := (Engine.get_physics_frames() - pasos) / s / Engine.physics_ticks_per_second
	rotulo.text = "%.1f FPS  %.2fx" % [imagenes / s, velocidad]
	desde_us = ahora
	imagenes = 0
	pasos = Engine.get_physics_frames()


func _input(evento: InputEvent) -> void:
	if evento is InputEventJoypadButton and evento.button_index == JOY_BUTTON_RIGHT_STICK and evento.pressed:
		rotulo.visible = not rotulo.visible
		print("Xbox: contador ", "puesto" if rotulo.visible else "quitado")


# ------------------------------------------------------------------ 2. bloques que no se ven

func mira_los_bloques() -> void:
	var nivel = GameManager.current_level if is_instance_valid(GameManager.current_level) else null
	if nivel != nivel_visto:
		nivel_visto = nivel
		celdas = {}
		escondidos = {}
		a_la_vista = Rect2i()
		espera_bloques = 3      # los mosaicos ponen sus escenas al final del primer cuadro
		return
	if nivel == null:
		return
	if espera_bloques > 0:
		espera_bloques -= 1
		if espera_bloques > 0:
			return
		reparte(nivel)
	if celdas.is_empty():
		return
	var pantalla := get_viewport()
	var mundo: Rect2 = (pantalla.get_canvas_transform().affine_inverse() * pantalla.get_visible_rect()).grow(48.0)
	var ahora := Rect2i(Vector2i((mundo.position / LADO).floor()), Vector2i.ZERO).expand(Vector2i((mundo.end / LADO).floor()) + Vector2i.ONE)
	if ahora == a_la_vista:
		return
	var antes := a_la_vista
	a_la_vista = ahora
	for y in range(antes.position.y, antes.end.y):
		for x in range(antes.position.x, antes.end.x):
			if not ahora.has_point(Vector2i(x, y)):
				esconde(Vector2i(x, y))
	for y in range(ahora.position.y, ahora.end.y):
		for x in range(ahora.position.x, ahora.end.x):
			if not antes.has_point(Vector2i(x, y)):
				ensena(Vector2i(x, y))


func reparte(nivel: Node) -> void:
	var quietos: Array[Node2D] = []
	var pila: Array[Node] = [nivel]
	while not pila.is_empty():
		for n in pila.pop_back().get_children():
			if n is Block or n is Coin:
				quietos.append(n)
			elif n is TileMap or n is TileMapLayer or (n.get_script() == null and (n.get_class() == "Node" or n.get_class() == "Node2D")):
				pila.append(n)
	if quietos.size() < POCOS:
		return
	for n in quietos:
		var c := Vector2i((n.global_position / LADO).floor())
		if not celdas.has(c):
			celdas[c] = []
		celdas[c].append(n)
	for c in celdas:
		esconde(c)
	print("Xbox: %d bloques y monedas en %d celdas; solo se dibujan los que se ven" % [quietos.size(), celdas.size()])


func esconde(c: Vector2i) -> void:
	if not celdas.has(c):
		return
	var quedan := []
	for n in celdas[c]:
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		if Vector2i((n.global_position / LADO).floor()) != c:
			continue            # se ha movido: se deja a la vista y se olvida
		quedan.append(n)
		if n.visible:
			n.visible = false
			escondidos[n] = true
	celdas[c] = quedan


func ensena(c: Vector2i) -> void:
	if not celdas.has(c):
		return
	for n in celdas[c]:
		if not is_instance_valid(n) or not escondidos.has(n):
			continue
		escondidos.erase(n)
		if n is Block and n.empty:
			continue            # lo golpearon mientras no se veía: el juego ya lo quitó de en medio
		n.visible = true


# ------------------------------------------------------------------ 3. volver a la partida

const FIRMES: Array[String] = ["Normal", "FrogNormal", "NormalLuigi", "Yoshi"]
const NADANDO: Array[String] = ["Swim", "TechnicalSwim"]
var apuntado := ""          # el último nivel que se apuntó


# ¿Está el primer jugador vivo, mandado por el mando y nadando o sobre suelo que seguirá ahí al volver a cargar el nivel?
func mira_el_suelo() -> void:
	if not is_instance_valid(GameManager.current_level):
		sitio_de = null
		return
	if sitio_de != GameManager.current_level:
		sitio_de = GameManager.current_level
		sitio = null
	if GameManager.autoscrolling or volviendo:
		return
	var j := CoopManager.get_first_alive_player()
	if j == null or not firme(j):
		return
	sitio = j.global_position


func firme(j: Player) -> bool:
	if j.dead or j.out_of_game or not is_instance_valid(j.state_machine.state):
		return false
	var estado := str(j.state_machine.state.name)
	if NADANDO.has(estado):
		return true
	if not j.is_on_floor() or not FIRMES.has(estado):
		return false
	for i in j.get_slide_collision_count():
		var choque := j.get_slide_collision(i)
		if choque.get_normal().y < -0.5:
			var suelo = choque.get_collider()
			if suelo is TileMap or suelo is TileMapLayer or suelo is SpinBlock or suelo is QuestionBlock or suelo is EmptyBlock:
				return true
			if suelo is StaticBody2D and not suelo is AnimatableBody2D and suelo.get_script() == null:
				return true
	return false


# Una vez por segundo: por dónde va. Sin partida en marcha (el título), se borra lo apuntado.
func apunta() -> void:
	if tarea != -1:
		if not WorkerThreadPool.is_task_completed(tarea):
			return
		WorkerThreadPool.wait_for_task_completion(tarea)
		tarea = -1
	if volviendo or TransitionManager.changing_scene:
		return
	if SaveManager.current_save == null or SaveManager.current_save.is_empty():
		olvida()
		return
	if OnlineManager.in_multiplayer_game or GameManager.playing_custom_level:
		olvida()
		return
	var r := retrato()
	if r.is_empty():
		return
	var bytes := var_to_bytes(r)
	var h := hash(bytes)
	if h == ultimo_hash:
		return
	ultimo_hash = h
	turno += 1
	hay_rastro = true
	tarea = WorkerThreadPool.add_task(escribe.bind(RASTROS[turno % 2], turno, bytes), false, "por dónde va la partida")


func escribe(ruta: String, numero: int, bytes: PackedByteArray) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	if f == null:
		return
	f.store_32(0)                 # hasta que no esté entero, no vale
	f.store_32(numero)
	f.store_32(bytes.size())
	f.store_32(hash(bytes))
	f.store_buffer(bytes)
	f.seek(0)
	f.store_32(VERSION)
	f.close()


func olvida() -> void:
	if not hay_rastro:
		return
	hay_rastro = false
	ultimo_hash = 0
	for r in RASTROS:
		if FileAccess.file_exists(r):
			DirAccess.remove_absolute(r)
	print("Xbox: sin partida en marcha; nada a lo que volver")


# Lo que tiene un recurso se apunta por su ruta; los objetos sueltos, no
func llano(v):
	match typeof(v):
		TYPE_OBJECT:
			return {"@": v.resource_path} if is_instance_valid(v) and v is Resource and v.resource_path != "" else null
		TYPE_DICTIONARY:
			var d := {}
			for k in v:
				d[llano(k)] = llano(v[k])
			return d
		TYPE_ARRAY:
			var a := []
			for x in v:
				a.append(llano(x))
			return a
	return v


func entero(v):
	match typeof(v):
		TYPE_DICTIONARY:
			if v.size() == 1 and v.has("@"):
				return load(v["@"]) if ResourceLoader.exists(v["@"]) else null
			var d := {}
			for k in v:
				d[entero(k)] = entero(v[k])
			return d
		TYPE_ARRAY:
			var a := []
			for x in v:
				a.append(entero(x))
			return a
	return v


const DE_LA_PARTIDA: Array[String] = ["coins_in_level", "time", "level_time", "checkpoint_level", "checkpoint_level_name", "checkpoint_position",
	"starting_level", "starting_level_path", "map_point_save", "current_map_path", "current_level_info", "reserved_item", "colours_enabled",
	"inf_lives", "star_points_goal", "time_played", "autumn", "check_point_run_states", "current_run_d_coins", "dragon_coins_collected",
	"red_coins_collected", "all_coins_collected", "peach_coin_collected", "yoshi_stored", "secret_clear", "coin_counter_coins_collected"]


func retrato() -> Dictionary:
	var gm := GameManager
	var cm := CoopManager
	var en_mapa: bool = is_instance_valid(gm.current_map) and gm.current_map.is_inside_tree() and not gm.current_map.is_queued_for_deletion()
	var nivel = gm.current_level if is_instance_valid(gm.current_level) and gm.current_level.is_inside_tree() and not gm.current_level.is_queued_for_deletion() else null
	if nivel == null and not en_mapa:
		return {}
	var estados := {}
	if nivel != null:
		var j := cm.get_first_any_player()
		if j != null and apuntado == nivel.scene_file_path and hay_rastro and (not firme(j) or not gm.can_pause):
			return {}               # en el aire, muriendo, en una tubería, al acabar…: vale lo último que se apuntó de este nivel
		estados = gm.run_states.duplicate()
		var nombres := []
		for h in nivel.get_children(true):
			nombres.append(h.name)
		estados[nivel.name] = nombres
	apuntado = nivel.scene_file_path if nivel != null else ""
	var d := {}
	for c in DE_LA_PARTIDA:
		d[c] = llano(gm.get(c))
	return {
		"archivo": SaveManager.selected_file,
		"partida": llano(SaveManager.current_save),
		"mundo": gm.current_campaign.resource_path,
		"cuentas": [gm.coins, gm.lives, gm.dragon_coins, gm.score, gm.star_points],
		"datos": d,
		"escena_previa": TransitionManager.cutscene_level,
		"nivel": nivel.scene_file_path if nivel != null else "",
		"sitio": sitio if nivel != null and sitio_de == nivel else null,
		"estados": llano(estados),
		"jugadores": cm.players_connected,
		"personajes": llano(cm.player_characters),
		"poderes": llano(cm.player_power_states),
		"poderes_propios": llano(cm.player_power_overrides),
		"yoshis": llano(cm.player_yoshis),
		"colores": llano(cm.yoshi_colours),
		"fuera": cm.game_overed_players.keys(),
		"caidos": cm.dead_players.keys(),
		"mandos": mandos(),
	}


# De quién es cada mando: el número de cada uno, o -1 si ese jugador usa el teclado
func mandos() -> Array[int]:
	var r: Array[int] = []
	for p in 4:
		var suyo := -1
		for e in InputMap.action_get_events("jump_" + str(p)):
			if e is InputEventJoypadButton:
				suyo = e.device
				break
		r.append(suyo)
	return r


func reparte_mandos(antes: Array, jugadores: int) -> void:
	var hay := Input.get_connected_joypads()
	var libres := hay.filter(func(x): return not antes.slice(0, jugadores).has(x))
	var asigna = load("res://Scripts/UI/device_assigner.gd").new()
	InputMap.load_from_project_settings()
	asigna.remove_inputs()
	for p in jugadores:
		var m: int = antes[p]
		if m < 0:
			continue
		if not hay.has(m) and not libres.is_empty():
			m = libres.pop_front()
		asigna.current_player_id = p
		asigna.assign_input_to_device(m)
	asigna.free()


func lee() -> Dictionary:
	var mejor := {}
	var mejor_numero := -1
	for ruta in RASTROS:
		var f := FileAccess.open(ruta, FileAccess.READ)
		if f == null:
			continue
		hay_rastro = true
		var version := f.get_32()
		var numero := f.get_32()
		var tam := f.get_32()
		var h := f.get_32()
		if version != VERSION or tam > 4194304 or numero <= mejor_numero:
			continue
		var bytes := f.get_buffer(tam)
		if bytes.size() != tam or hash(bytes) != h:
			continue
		var r = bytes_to_var(bytes)
		if r is Dictionary:
			mejor = r
			mejor_numero = numero
	turno = maxi(mejor_numero, 0)
	return mejor


# La llama la primera pantalla cuando la ROM es buena. Devuelve si hay adónde volver; si no, el juego empieza como siempre.
func vuelve(vieja: Node) -> bool:
	if not aqui:
		return false
	var r := lee()
	if r.is_empty():
		return false
	# Si al volver el juego se cerró dos veces seguidas, no se insiste
	var van := int(FileAccess.get_file_as_string(INTENTOS)) if FileAccess.file_exists(INTENTOS) else 0
	if van >= 2 or not ResourceLoader.exists(r.nivel if r.nivel != "" else r.datos.current_map_path):
		print("Xbox: no se vuelve a la partida (intentos %d)" % van)
		DirAccess.remove_absolute(INTENTOS)
		olvida()
		return false
	var f := FileAccess.open(INTENTOS, FileAccess.WRITE)
	if f:
		f.store_string(str(van + 1))
		f.close()
	vuelve_de_verdad(r, vieja)
	return true


func vuelve_de_verdad(r: Dictionary, vieja: Node) -> void:
	volviendo = true
	# Los mandos aparecen un instante después de abrir; con B apretado se empieza por el título
	for i in 14:
		await get_tree().create_timer(0.05, true, false, true).timeout
		for m in Input.get_connected_joypads():
			if Input.is_joy_button_pressed(m, JOY_BUTTON_B):
				print("Xbox: con B, al título")
				DirAccess.remove_absolute(INTENTOS)
				volviendo = false
				olvida()
				vieja.proceed()
				return
	var gm := GameManager
	var cm := CoopManager
	print("Xbox: se vuelve a ", r.nivel if r.nivel != "" else r.datos.current_map_path, " · ", r.sitio, " · jugadores ", r.jugadores)
	SaveManager.selected_file = r.archivo
	SaveManager.current_save = entero(r.partida)
	gm.current_campaign = load(r.mundo)
	cm.players_connected = r.jugadores
	cm.player_characters = entero(r.personajes)
	reparte_mandos(r.mandos, r.jugadores)
	SaveManager.apply_data()
	cm.player_power_states = entero(r.poderes)
	cm.player_power_overrides = entero(r.poderes_propios)
	cm.player_yoshis = entero(r.yoshis)
	cm.yoshi_colours = entero(r.colores)
	for c in DE_LA_PARTIDA:
		if r.datos.has(c):
			gm.set(c, entero(r.datos[c]))
	cuentas(r)
	if r.nivel == "":
		TransitionManager.transition_to_map(gm.current_map_path, vieja, false, gm.map_point_save)
		await TransitionManager.level_transitioned
		cuentas(r)
	else:
		for p in r.fuera:
			cm.game_overed_players[p] = null
		for p in r.caidos:
			cm.dead_players[p] = null
		TransitionManager.cutscene_level = r.escena_previa
		gm.run_states = entero(r.estados)
		Level.first_load = false
		Player.first_load = false
		# Ocho niveles empiezan sacando a los jugadores por una tubería. Con esto puesto mientras carga, el juego cree que ya vienen de una
		cm.pipe_exiting = r.sitio != null
		TransitionManager.transition_to_level(r.nivel, vieja, false, r.sitio)
		await TransitionManager.level_transitioned
		cm.pipe_exiting = false
		cuentas(r)
		gm.time = r.datos.time
		await get_tree().physics_frame
		for j in cm.alive_players.values():
			if is_instance_valid(j):
				j.disable_damage(false)     # sin parpadeo: si la pausa lo pilla oculto, no se le ve hasta continuar
				j.camera.reset_smoothing()
		if r.sitio != null:
			cm.coop_camera.global_position = r.sitio
		# En cuanto se abre el telón, en pausa: quien vuelve decide cuándo seguir
		await get_tree().create_timer(1.1, true, false, true).timeout
		var j := cm.get_first_any_player()
		if j != null and gm.can_pause and not gm.game_paused and not get_tree().paused:
			var menu := j.find_child("PauseMenu", true, false)
			if menu != null:
				menu.pause_game()
	volviendo = false
	await get_tree().create_timer(5.0, true, false, true).timeout
	DirAccess.remove_absolute(INTENTOS)


func cuentas(r: Dictionary) -> void:
	GameManager.coins = r.cuentas[0]
	GameManager.lives = r.cuentas[1]
	GameManager.dragon_coins = r.cuentas[2]
	GameManager.score = r.cuentas[3]
	GameManager.star_points = r.cuentas[4]
