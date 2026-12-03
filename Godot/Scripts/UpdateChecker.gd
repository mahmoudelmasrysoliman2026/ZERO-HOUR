extends Node

signal update_available(version: String, notes: String, download_url: String, force_update: bool)
signal check_failed(message: String)

const MANIFEST_URL := "https://mahmoudelmasrysoliman2026.github.io/ZERO-HOUR/Godot/updates/android.json"

@export var current_version: String = "0.1.0"

func _ready() -> void:
	check_for_update()

func check_for_update() -> void:
	var request := HTTPRequest.new()
	request.timeout = 12.0
	add_child(request)
	request.request_completed.connect(_on_request_completed.bind(request))
	var error := request.request(MANIFEST_URL)
	if error != OK:
		check_failed.emit("Could not start update check (error %d)." % error)
		request.queue_free()

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest) -> void:
	request.queue_free()
	if result != HTTPRequest.RESULT_SUCCESS:
		check_failed.emit("Update check could not reach the server.")
		return
	if response_code != 200:
		check_failed.emit("Update server returned HTTP %d." % response_code)
		return

	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		check_failed.emit("Update manifest is not a valid JSON object.")
		return

	var remote := str(parsed.get("version", ""))
	if not _is_valid_version(remote):
		check_failed.emit("Update manifest contains an invalid version.")
		return
	if not _is_valid_version(current_version):
		check_failed.emit("The installed game version is invalid.")
		return

	if _is_newer(remote, current_version):
		update_available.emit(
			remote,
			str(parsed.get("notes", "")),
			str(parsed.get("downloadUrl", "")),
			bool(parsed.get("forceUpdate", false))
		)

func _is_valid_version(version: String) -> bool:
	var parts := version.split(".")
	if parts.size() != 3:
		return false
	for part in parts:
		if part.is_empty() or not part.is_valid_int() or int(part) < 0:
			return false
	return true

func _is_newer(candidate: String, installed: String) -> bool:
	var candidate_parts := candidate.split(".")
	var installed_parts := installed.split(".")
	for index in range(3):
		var candidate_number := int(candidate_parts[index])
		var installed_number := int(installed_parts[index])
		if candidate_number != installed_number:
			return candidate_number > installed_number
	return false
