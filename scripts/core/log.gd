class_name Log
extends RefCounted

enum Level { DEBUG, INFO, WARN, ERROR }

static var level: int = Level.INFO

static func debug(message: String) -> void:
    if level <= Level.DEBUG:
        print("[DEBUG] ", message)

static func info(message: String) -> void:
    if level <= Level.INFO:
        print("[INFO] ", message)

static func warn(message: String) -> void:
    push_warning(message)

static func error(message: String) -> void:
    push_error(message)
