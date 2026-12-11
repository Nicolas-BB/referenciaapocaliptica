class_name VersionRules
extends RefCounted
## Pure rules for the game version: only PCs with the same version play together (L4-Ok).
## Only a release writes the version (V1-A); without one, the game is the development
## version, and two development games connect to each other (L7-Ok).

const DEVELOPMENT_NAME := "versão de desenvolvimento"


## The version written by the release in the project settings, or "" without one.
static func current() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "")).strip_edges()


## True when both PCs can play together.
static func versions_match(server_version: String, my_version: String) -> bool:
	return server_version.strip_edges() == my_version.strip_edges()


## "0.1.0", or "versão de desenvolvimento" when there is no version.
static func version_name(version: String) -> String:
	var clean := version.strip_edges()
	return DEVELOPMENT_NAME if clean.is_empty() else clean


## "versão 0.1.0", or "versão de desenvolvimento": for the server panel and the terminal.
static func version_label(version: String) -> String:
	var clean := version.strip_edges()
	return DEVELOPMENT_NAME if clean.is_empty() else "versão %s" % clean


## The message the menu shows when the versions are different (L4-Ok, L7-Ok).
static func mismatch_message(server_version: String, my_version: String) -> String:
	return (
		"Versão diferente: o servidor está na %s e você na %s."
		% [version_name(server_version), version_name(my_version)]
	)
