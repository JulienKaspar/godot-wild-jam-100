extends Node

@warning_ignore_start("unused_signal")

signal body_hovered(CelestialBody)
signal body_unhovered(CelestialBody)

signal request_planet_select(CelestialBody)
signal planet_selected(CelestialBody)

signal body_grab_start(CelestialBody)
signal body_grab_end(CelestialBody)
signal request_grab_release

signal bark_changed(CelestialBody)
signal interaction_discovered(CelestialBody, BodyInteraction)

signal pressed_escape

signal hide_cursor_request(MouseMode)
signal show_cursor_request

signal button_clicked(TextureButton)

signal planet_spawner_appears(PlanetSpawner)
signal planet_spawner_activates(PlanetSpawner, CelestialBody)

signal zoom_changed(float)
signal speed_changed(float)

signal debug_toggle_clickable_areas(bool)
signal debug_spawn_planet()
