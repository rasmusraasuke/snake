package client

import "core:fmt"
import "core:mem"
import "core:net"
import "core:os"
import "core:thread"

import rl "vendor:raylib"

import com "../common"

Connection :: struct {
	socket: net.TCP_Socket,
}

main :: proc() {
	tracking: mem.Tracking_Allocator
	mem.tracking_allocator_init(&tracking, context.allocator)
	context.allocator = mem.tracking_allocator(&tracking)
	defer com.report_leaks(&tracking)
	defer mem.tracking_allocator_destroy(&tracking)

	rl.InitWindow(800, 450, "Snake")
	rl.SetTargetFPS(60)

	SERVER_PORT :: 8000
	endpoint := net.Endpoint {
		address = net.IP4_Loopback,
		port    = SERVER_PORT,
	}

	sock, dial_err := net.dial_tcp_from_endpoint(endpoint)
	if dial_err != nil {
		fmt.eprintln("connect error:", dial_err)
		os.exit(1)
	}

	fmt.printfln("Connected to port {}", SERVER_PORT)

	conn := Connection {
		socket = sock,
	}

	rt := thread.create(receiver_thread)
	rt.data = &conn
	rt.init_context = context
	thread.start(rt)

	input: Input
	for !rl.WindowShouldClose() {
		input = handle_input(&conn)
		update()
		draw()
	}

	fmt.println("exited")
	net.close(sock)
	thread.join(rt)
	thread.destroy(rt)
	rl.CloseWindow()
}


receiver_thread :: proc(t: ^thread.Thread) {
	conn := (^Connection)(t.data)

	buf: [4096]byte
	for {
		n, err := net.recv_tcp(conn.socket, buf[:])
		if err != nil || n == 0 {
			fmt.eprintln("connection closed")
			return
		}
		fmt.printfln("[server sent] %s", string(buf[:n]))
	}
}
