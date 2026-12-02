extends Node

const SUPABASE_URL := "https://mnotwwpkfqsimhgbcag.supabase.co"
const SUPABASE_KEY := "sb_publishable_Dh91Z04QzNOP1Vz8qLfLeg_mGssXB5t"

signal leaderboard_loaded(entries: Array)
signal sync_finished(ok: bool)

var device_id := ""
var display_name := "Player"
var http_sync: HTTPRequest
var http_board: HTTPRequest

func _ready():
	device_id = OS.get_unique_id()
	if device_id.is_empty():
		device_id = "guest_" + str(Time.get_unix_time_from_system())
		
	http_sync = HTTPRequest.new()
	http_sync.request_completed.connect(_on_sync_completed)
	add_child(http_sync)
	
	http_board = HTTPRequest.new()
	http_board.request_completed.connect(_on_board_completed)
	add_child(http_board)

func _build_headers(extra: Array = []) -> PackedStringArray:
	var headers = PackedStringArray([
		"apikey: " + SUPABASE_KEY,
		"Content-Type: application/json"
	])
	for h in extra:
		headers.append(h)
	return headers

func sync_player(best_score: int, lifetime_score: int):
	var clean_name = display_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Player"
	var url = SUPABASE_URL + "/rest/v1/players?on_conflict=device_id"
	var payload = JSON.stringify({
		"device_id": device_id,
		"display_name": clean_name,
		"best_score": best_score,
		"lifetime_score": lifetime_score
	})
	var headers = _build_headers(["Prefer: resolution=merge-duplicates"])
	http_sync.request(url, headers, HTTPClient.METHOD_POST, payload)

func fetch_leaderboard(limit: int = 8):
	var url = SUPABASE_URL + "/rest/v1/players?select=device_id,display_name,best_score&order=best_score.desc&limit=" + str(limit)
	http_board.request(url, _build_headers(), HTTPClient.METHOD_GET)

func _on_sync_completed(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray):
	var ok = (result == HTTPRequest.RESULT_SUCCESS and response_code < 300)
	sync_finished.emit(ok)
	if ok:
		fetch_leaderboard(8)

func _on_board_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	if result != HTTPRequest.RESULT_SUCCESS or response_code >= 300:
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if data is Array:
		leaderboard_loaded.emit(data)
