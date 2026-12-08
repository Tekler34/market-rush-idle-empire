class_name StaffTasks
extends RefCounted

var owners: Dictionary[String, String] = {}

func reserve(key: String, role: String) -> bool:
	if key.is_empty() or owners.has(key) or owners.values().has(role):
		return false
	owners[key] = role
	return true

func release(key: String, role: String) -> void:
	if owners.get(key, "") == role:
		owners.erase(key)
