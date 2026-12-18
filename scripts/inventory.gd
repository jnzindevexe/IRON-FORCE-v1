extends Node

signal inventory_changed(items: Array)
var items: Array[String] = []
const CAPACITY := 12

func add_item(item_name: String) -> bool:
	if items.size()>=CAPACITY:
		return false
	items.append(item_name)
	inventory_changed.emit(items.duplicate())
	return true

func remove_item(index: int) -> void:
	if index>=0 and index<items.size():
		items.remove_at(index)
		inventory_changed.emit(items.duplicate())

func get_items() -> Array[String]:
	return items.duplicate()

func get_capacity() -> int:
	return CAPACITY
