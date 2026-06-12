package client

import rl "vendor:raylib"

Input :: struct {
	key: int,
	mouse: rl.Vector2,
	mouse_down : bool,
	mouse_released : bool,
}