package client

import "core:fmt"
import rl "vendor:raylib"

handle_input :: proc() {
	key := rl.GetKeyPressed()
	for key != rl.KeyboardKey.KEY_NULL {
		#partial switch key {
		case .W:
			fmt.println("W")
		case .A:
			fmt.println("A")
		case .S:
			fmt.println("S")
		case .D:
			fmt.println("D")
		case:
			fmt.println("?")
		}
		key = rl.GetKeyPressed()
	}
}

update :: proc() {
}

draw :: proc() {
	rl.BeginDrawing()
	rl.ClearBackground(rl.RAYWHITE)
	rl.DrawText("Snake", 190, 200, 20, rl.GRAY)
	rl.EndDrawing()
}
