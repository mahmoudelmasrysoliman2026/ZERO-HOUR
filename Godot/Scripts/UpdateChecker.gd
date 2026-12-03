extends Node
signal update_available(version: String, notes: String, download_url: String, force_update: bool)
signal check_failed(message: String)

const MANIFEST_URL := "https://mahmoudelmasrysoliman2026.github.io/ZERO-HOUR/Godot/updates/android.json"
@export var current_version := "0.1.0"

func _ready() -> void:
	check_for_update()

func check_for_update() -> void:
	var request := HTTPRequest.new()
	add_child(request)
	request.request_completed.connect(_on_request_completed)
	var err := request.request(MANIFEST_URL)
	if err != OK:
		check_failed.emit("Could not start update check")

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		check_failed.emit("Update check failed (HTTP %d)" % response_code)
		return
	var parsed = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		check_failed.emit("Invalid update manifest")
		return
	var remote := str(parsed.get("version", "0.0.0"))
	if remote.is_valid_int() or remote.split(".").size() != 3:
		return
	if _is_newer(remote, current_version):
		update_available.emit(remote, str(parsed.get("notes", "")), str(parsed.get("downloadUrl", "")), bool(parsed.get("forceUpdate", false)))

func _is_newer(a: String, b: String) -> bool:
	var av := a.split(".")
	var bv := b.split(".")
	for i in range(3):
		var x := int(av[i]) if i < av.size() else 0
		var y := int(bv[i]) if i < bv.size() else 0
		if x != y: return x > y
	return false
