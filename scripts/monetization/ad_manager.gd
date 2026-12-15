class_name AdManager
extends Node

## Manager nativ Google AdMob Rewarded Ads pentru CRUCIBLE (Android).

signal rewarded_ad_completed(rewarded: bool)
signal ad_status_message(msg: String)
signal ad_loading_changed(is_loading: bool)
signal test_ad_requested(ad_unit_id: String)

const ADMOB_APP_ID := "ca-app-pub-6646690746772854~8711199576"
const PROD_REWARDED_AD_UNIT_ID := "ca-app-pub-6646690746772854/3151576125"
const TEST_REWARDED_AD_UNIT_ID := "ca-app-pub-3940256099942544/5224354917"

var _native_admob: Object = null
var _native_ready: bool = false
var _loading: bool = false
var _show_when_loaded: bool = false
var _pending_reward: bool = false


func _ready() -> void:
	_init_native_admob()


func get_active_ad_unit_id() -> String:
	return TEST_REWARDED_AD_UNIT_ID if OS.is_debug_build() else PROD_REWARDED_AD_UNIT_ID


func _init_native_admob() -> void:
	if not OS.has_feature("android"):
		return

	if Engine.has_singleton("CrucibleAdMob"):
		_native_admob = Engine.get_singleton("CrucibleAdMob")
	elif Engine.has_singleton("PoingGodotAdMob"):
		_native_admob = Engine.get_singleton("PoingGodotAdMob")
	elif Engine.has_singleton("AdmobPlugin"):
		_native_admob = Engine.get_singleton("AdmobPlugin")

	if _native_admob != null:
		_native_admob.connect("on_rewarded_ad_loaded", _on_native_loaded)
		_native_admob.connect("on_user_earned_reward", _on_native_rewarded)
		_native_admob.connect("on_rewarded_ad_closed", _on_native_closed)
		_native_admob.connect("on_rewarded_ad_failed_to_load", _on_native_failed)
		_native_admob.call("initialize")
		preload_rewarded_ad()


func is_native_sdk_active() -> bool:
	return _native_admob != null


func preload_rewarded_ad() -> void:
	if _native_admob == null or _loading:
		return
	_native_ready = false
	_loading = true
	_native_admob.call("load_rewarded_ad", get_active_ad_unit_id())


func show_rewarded_ad() -> void:
	_pending_reward = false
	if _native_admob != null:
		if _native_ready:
			_native_ready = false
			_show_when_loaded = false
			ad_loading_changed.emit(false)
			_native_admob.call("show_rewarded_ad")
		else:
			_show_when_loaded = true
			ad_loading_changed.emit(true)
			ad_status_message.emit("Se încarcă reclama Google...")
			if not _loading:
				preload_rewarded_ad()
	else:
		test_ad_requested.emit(get_active_ad_unit_id())


func finish_test_ad(completed: bool) -> void:
	rewarded_ad_completed.emit(completed)


func _on_native_loaded() -> void:
	_loading = false
	_native_ready = true
	if _show_when_loaded:
		_show_when_loaded = false
		ad_loading_changed.emit(false)
		show_rewarded_ad()


func _on_native_rewarded(_currency: String = "", _amount: int = 1) -> void:
	_pending_reward = true


func _on_native_closed() -> void:
	var granted := _pending_reward
	_pending_reward = false
	_native_ready = false
	ad_loading_changed.emit(false)
	rewarded_ad_completed.emit(granted)
	preload_rewarded_ad()


func _on_native_failed(err_msg: String = "") -> void:
	_loading = false
	_native_ready = false
	ad_loading_changed.emit(false)
	if _show_when_loaded:
		_show_when_loaded = false
		var detail := "Nu s-a putut încărca reclama Google."
		if not err_msg.is_empty():
			detail += "\n" + err_msg
		ad_status_message.emit(detail)
