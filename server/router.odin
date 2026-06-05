package server

import com "../common"
import "core:fmt"

route :: proc(buf: ^[2]u8) {
	type := com.Message_Type(buf[0])
	switch type {
	case .Input:
		moved := buf[1]
		fmt.printfln("client moved: {}", moved)
	}
}
