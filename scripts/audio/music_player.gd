extends AudioStreamPlayer

## Глобальная фоновая музыка (autoload). Не умолкает при паузе и смене локации,
## но становится тише (dimmed). Громкости задаются через @export.

@export var music_stream: AudioStream
@export var normal_volume_db: float = -14.0
@export var dimmed_volume_db: float = -28.0
@export var fade_speed: float = 6.0

var p_target_db: float = -14.0
var p_dim_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if music_stream != null:
		stream = music_stream
	_ensure_loop()
	volume_db = normal_volume_db
	p_target_db = normal_volume_db
	play()


## Зацикливает WAV-плейсхолдер (loop-параметры задаются в рантайме).
func _ensure_loop() -> void:
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = _wav_frame_count(wav)


func _wav_frame_count(wav: AudioStreamWAV) -> int:
	var sample_bytes: int = 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
	var channels: int = 2 if wav.stereo else 1
	var frame_bytes: int = sample_bytes * channels
	if frame_bytes <= 0:
		return 0
	return wav.data.size() / frame_bytes


## Приглушить/вернуть громкость (например, на паузе).
func set_dimmed(dimmed: bool) -> void:
	p_dim_timer = 0.0
	p_target_db = dimmed_volume_db if dimmed else normal_volume_db


## Приглушить на время (например, на смене локации), затем вернуть громкость.
func dim_for(seconds: float) -> void:
	p_target_db = dimmed_volume_db
	p_dim_timer = seconds


func _process(delta: float) -> void:
	if p_dim_timer > 0.0:
		p_dim_timer -= delta
		if p_dim_timer <= 0.0:
			p_target_db = normal_volume_db
	volume_db = lerpf(volume_db, p_target_db, 1.0 - exp(-fade_speed * delta))
