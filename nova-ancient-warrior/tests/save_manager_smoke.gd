extends SceneTree

const SaveManagerScript = preload("res://scripts/save_manager.gd")
const SAVE_TEST_PATH := "user://nova_profile_smoke.cfg"
const LEGACY_TEST_PATH := "user://nova_profile_legacy_smoke.cfg"
const RECOVERY_TEST_PATH := "user://nova_profile_recovery_smoke.cfg"
const FUTURE_TEST_PATH := "user://nova_profile_future_smoke.cfg"


func _initialize() -> void:
	call_deferred("_run_save_smoke")


func _run_save_smoke() -> void:
	var test_path := SAVE_TEST_PATH
	_remove_test_files()
	var writer := SaveManagerScript.new()
	writer.file_path = test_path
	writer.name = "SaveSmokeWriter"
	get_root().add_child(writer)
	await process_frame
	if not writer.record_checkpoint(2, 1200, 2):
		_fail("Could not persist first checkpoint")
		return
	if not writer.set_audio_options(0.4, 0.6):
		_fail("Could not persist audio settings")
		return
	if not writer.set_graphics_quality("high"):
		_fail("Could not persist graphics quality")
		return
	var reader := SaveManagerScript.new()
	reader.file_path = test_path
	reader.name = "SaveSmokeReader"
	get_root().add_child(reader)
	await process_frame
	if int(reader.profile.get("best_score", 0)) != 1200 or int(reader.profile.get("highest_wave", 0)) != 2:
		_fail("Checkpoint score or wave was not restored")
		return
	if int(reader.profile.get("total_souls", 0)) != 2 or int(reader.profile.get("pending_souls", 0)) != 2:
		_fail("Checkpoint souls were not safely banked")
		return
	if int(reader.profile.get("unlocked_chapter", 0)) != 1:
		_fail("A regular wave incorrectly unlocked a chapter")
		return
	if str(reader.profile.get("graphics_quality", "")) != "high":
		_fail("Graphics quality was not restored")
		return
	if reader.set_graphics_quality("ultra"):
		_fail("Unsupported graphics quality was accepted")
		return
	if not reader.record_checkpoint(3, 1800, 4):
		_fail("Could not persist boss checkpoint")
		return
	reader.load_profile()
	if int(reader.profile.get("total_souls", 0)) != 4:
		_fail("Checkpoint retry double-counted or lost souls")
		return
	if not reader.record_run(3, 2000, 4, true):
		_fail("Could not persist boss victory")
		return
	reader.load_profile()
	if int(reader.profile.get("unlocked_chapter", 0)) != 2 or not bool(reader.profile.get("boss_defeated", false)):
		_fail("Boss victory did not unlock chapter two")
		return
	if int(reader.profile.get("total_souls", 0)) != 4:
		_fail("End-of-run reward double-counted checkpointed souls")
		return
	if int(reader.upgrade_cost("blade")) != 3 or not reader.purchase_upgrade("blade"):
		_fail("Blade upgrade purchase failed despite enough souls")
		return
	reader.load_profile()
	if int(reader.profile.get("upgrade_blade", 0)) != 1 or int(reader.profile.get("total_souls", 0)) != 1:
		_fail("Purchased upgrade or remaining soul balance was not saved")
		return
	if not reader.begin_run():
		_fail("Could not begin a fresh run")
		return
	reader.load_profile()
	if int(reader.profile.get("pending_souls", -1)) != 0:
		_fail("Run-local pending souls were not reset")
		return
	var recovery_writer := SaveManagerScript.new()
	recovery_writer.file_path = RECOVERY_TEST_PATH
	recovery_writer.name = "SaveSmokeRecoveryWriter"
	get_root().add_child(recovery_writer)
	await process_frame
	recovery_writer.profile["best_score"] = 600
	if not recovery_writer.save_profile():
		_fail("Could not create first recovery save")
		return
	recovery_writer.profile["best_score"] = 700
	if not recovery_writer.save_profile():
		_fail("Could not rotate the previous save into a backup")
		return
	if not FileAccess.file_exists("%s.bak" % RECOVERY_TEST_PATH):
		_fail("A backup save was not created")
		return
	var backup_probe := ConfigFile.new()
	if backup_probe.load("%s.bak" % RECOVERY_TEST_PATH) != OK:
		_fail("The rotated backup could not be parsed")
		return
	if int(backup_probe.get_value("profile", "best_score", 0)) != 600:
		_fail("The rotated backup did not preserve the previous profile")
		return

	var corrupt_file := FileAccess.open(RECOVERY_TEST_PATH, FileAccess.WRITE)
	if corrupt_file == null:
		_fail("Could not create corrupted-primary recovery fixture")
		return
	corrupt_file.store_string("invalid config payload")
	corrupt_file.close()

	var recovery_reader := SaveManagerScript.new()
	recovery_reader.file_path = RECOVERY_TEST_PATH
	recovery_reader.name = "SaveSmokeRecoveryReader"
	get_root().add_child(recovery_reader)
	await process_frame
	if int(recovery_reader.profile.get("best_score", 0)) != 600:
		_fail("Corrupted primary save did not recover the previous backup")
		return
	recovery_reader.profile["best_score"] = 650
	if not recovery_reader.save_profile():
		_fail("Recovered save could not be written back safely")
		return
	if not FileAccess.file_exists("%s.bak" % RECOVERY_TEST_PATH):
		_fail("Valid backup was not retained after primary recovery")
		return

	var recovery_verifier := SaveManagerScript.new()
	recovery_verifier.file_path = RECOVERY_TEST_PATH
	recovery_verifier.name = "SaveSmokeRecoveryVerifier"
	get_root().add_child(recovery_verifier)
	await process_frame
	if int(recovery_verifier.profile.get("best_score", 0)) != 650:
		_fail("Repaired primary save could not be loaded")
		return

	var future_config := ConfigFile.new()
	future_config.set_value("meta", "schema_version", 99)
	future_config.set_value("profile", "best_score", 900)
	if future_config.save(FUTURE_TEST_PATH) != OK:
		_fail("Could not create future-schema safety fixture")
		return
	var future_manager := SaveManagerScript.new()
	future_manager.file_path = FUTURE_TEST_PATH
	future_manager.name = "SaveSmokeFutureSchema"
	get_root().add_child(future_manager)
	await process_frame
	if int(future_manager.profile.get("best_score", -1)) != 0:
		_fail("Unsupported future save schema should not be interpreted as current data")
		return
	if future_manager.save_profile():
		_fail("Current save manager must not overwrite a newer save schema")
		return
	var future_probe := ConfigFile.new()
	if future_probe.load(FUTURE_TEST_PATH) != OK or int(future_probe.get_value("profile", "best_score", 0)) != 900:
		_fail("Future-schema save was modified by an older save manager")
		return

	var legacy_config := ConfigFile.new()
	legacy_config.set_value("meta", "schema_version", 2)
	legacy_config.set_value("profile", "best_score", 777)
	legacy_config.set_value("profile", "total_souls", 5)
	legacy_config.set_value("profile", "upgrade_guard", 1)
	if legacy_config.save(LEGACY_TEST_PATH) != OK:
		_fail("Could not create schema-v2 migration fixture")
		return
	var migrated := SaveManagerScript.new()
	migrated.file_path = LEGACY_TEST_PATH
	migrated.name = "SaveSmokeMigration"
	get_root().add_child(migrated)
	await process_frame
	if int(migrated.profile.get("schema_version", 0)) != 3:
		_fail("Legacy schema was not upgraded to version 3")
		return
	if str(migrated.profile.get("graphics_quality", "")) != "balanced":
		_fail("Schema-v2 save did not receive the safe Balanced default")
		return
	if int(migrated.profile.get("best_score", 0)) != 777 or int(migrated.profile.get("total_souls", 0)) != 5 or int(migrated.profile.get("upgrade_guard", 0)) != 1:
		_fail("Schema migration did not preserve existing progression")
		return
	if not migrated.save_profile():
		_fail("Migrated schema-v3 profile could not be saved")
		return

	_remove_test_files()
	writer.queue_free()
	reader.queue_free()
	migrated.queue_free()
	recovery_writer.queue_free()
	recovery_reader.queue_free()
	recovery_verifier.queue_free()
	future_manager.queue_free()
	print("Save manager smoke test passed: progression, preferences, v2-to-v3 migration, backup recovery, repair and future-schema protection")
	quit(0)


func _remove_test_files() -> void:
	for path in [SAVE_TEST_PATH, LEGACY_TEST_PATH, RECOVERY_TEST_PATH, FUTURE_TEST_PATH]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s.bak" % path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s.tmp" % path))
		DirAccess.remove_absolute(ProjectSettings.globalize_path("%s.corrupt" % path))


func _fail(message: String) -> void:
	push_error(message)
	_remove_test_files()
	quit(1)
