extends Node2D

@export_group("Fondo 3 (Lejos)")
@export var velocidad_fondo3: float = 25.0
## -1.0 = empieza hacia la izquierda, 1.0 = empieza hacia la derecha, 0.0 = quieto
@export_range(-1.0, 1.0, 1.0) var direccion_inicial_fondo3: float = -1.0
## Distancia máxima en píxeles desde su origen
@export var distancia_max_fondo3: float = 120.0
@export var pausa_en_extremos_fondo3: float = 0.0

@export_group("Fondo 2 (Medio)")
@export var velocidad_fondo2: float = 10.0
@export_range(-1.0, 1.0, 1.0) var direccion_inicial_fondo2: float = 1.0
@export var distancia_max_fondo2: float = 100.0
@export var pausa_en_extremos_fondo2: float = 0.0

@export_group("Fondo 1 (Cerca)")
@export var velocidad_fondo1: float = 35.0
@export_range(-1.0, 1.0, 1.0) var direccion_inicial_fondo1: float = -1.0
@export var distancia_max_fondo1: float = 120.0
@export var pausa_en_extremos_fondo1: float = 0.0

@onready var fondo3: Node2D = $"Fondo3"
@onready var fondo2: Node2D = $"Fondo2"
@onready var fondo1: Node2D = $"Fondo1"

# Estado interno de cada capa:
# sentido: 1 = alejándose del origen, -1 = regresando al origen
var _origen3: float
var _sentido3: int = 1
var _pausa3: float = 0.0

var _origen2: float
var _sentido2: int = 1
var _pausa2: float = 0.0

var _origen1: float
var _sentido1: int = 1
var _pausa1: float = 0.0

func _ready() -> void:
	_origen3 = fondo3.position.x
	_origen2 = fondo2.position.x
	_origen1 = fondo1.position.x

func _process(delta: float) -> void:
	var res3 := _actualizar_oscilacion(fondo3, _origen3, velocidad_fondo3, direccion_inicial_fondo3, distancia_max_fondo3, pausa_en_extremos_fondo3, _sentido3, _pausa3, delta)
	_sentido3 = res3.sentido
	_pausa3 = res3.pausa

	var res2 := _actualizar_oscilacion(fondo2, _origen2, velocidad_fondo2, direccion_inicial_fondo2, distancia_max_fondo2, pausa_en_extremos_fondo2, _sentido2, _pausa2, delta)
	_sentido2 = res2.sentido
	_pausa2 = res2.pausa

	var res1 := _actualizar_oscilacion(fondo1, _origen1, velocidad_fondo1, direccion_inicial_fondo1, distancia_max_fondo1, pausa_en_extremos_fondo1, _sentido1, _pausa1, delta)
	_sentido1 = res1.sentido
	_pausa1 = res1.pausa

func _actualizar_oscilacion(
	nodo: Node2D,
	origen_x: float,
	velocidad: float,
	dir_inicial: float,
	distancia_max: float,
	tiempo_pausa: float,
	sentido: int,
	pausa_restante: float,
	delta: float
) -> Dictionary:
	if is_zero_approx(dir_inicial) or distancia_max <= 0.0 or velocidad <= 0.0:
		return {"sentido": sentido, "pausa": pausa_restante}

	if pausa_restante > 0.0:
		pausa_restante = maxf(0.0, pausa_restante - delta)
		return {"sentido": sentido, "pausa": pausa_restante}

	var dir_movimiento := signf(dir_inicial) * float(sentido)
	nodo.position.x += dir_movimiento * velocidad * delta

	var desplazamiento := nodo.position.x - origen_x
	var objetivo_signo := signf(dir_inicial)

	if sentido == 1:
		# Avanzando desde el origen hacia el límite en dir_inicial
		if absf(desplazamiento) >= distancia_max:
			nodo.position.x = origen_x + objetivo_signo * distancia_max
			sentido = -1
			pausa_restante = tiempo_pausa
	else:
		# Regresando hacia el origen; detecta si ya cruzó o llegó a origen_x
		if desplazamiento * objetivo_signo <= 0.0:
			nodo.position.x = origen_x
			sentido = 1
			pausa_restante = tiempo_pausa

	return {"sentido": sentido, "pausa": pausa_restante}
