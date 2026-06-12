package client

import "core:fmt"
import "core:net"
import rl "vendor:raylib"

import com "../common"

handle_input :: proc(conn: ^Connection) -> Input {
	key := rl.GetKeyPressed()
	key_value := 0b0000
	
	#partial switch key {
	case .W:
		key_value |= (1 << 3)
	case .A:
		key_value |= (1 << 2)
	case .S:
		key_value |= (1 << 1)
	case .D:
		key_value |= (1 << 0)
	}
	
	if key_value > 0 {
		buf := [2]byte{u8(com.Message_Type.Input), u8(key_value)}
		_, err := net.send_tcp(conn.socket, buf[:])
		if err != nil {
			fmt.eprintfln("Error sending input: {}", err)
		}
	}
	
	return Input{
		key = key_value,
		mouse = rl.GetMousePosition(),
		mouse_down = rl.IsMouseButtonDown(.LEFT),
		mouse_released = rl.IsMouseButtonReleased(.LEFT),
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
