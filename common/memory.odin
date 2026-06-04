package common

import "core:mem"
import "core:fmt"

report_leaks :: proc(t: ^mem.Tracking_Allocator) -> bool {
	if len(t.allocation_map) == 0 {
		fmt.println("[mem] no leaks detected")
		return false
	}
	for _, leak in t.allocation_map {
		fmt.printfln("[mem] LEAK  %v bytes  allocated at %v", leak.size, leak.location)
	}
	return true
}
