package client

import "core:fmt"
import "core:mem"
import "core:net"
import "core:os"
import "core:thread"

import com "../common"

Conn :: struct {
	socket: net.TCP_Socket,
}

main :: proc() {
	tracking: mem.Tracking_Allocator
	mem.tracking_allocator_init(&tracking, context.allocator)
	context.allocator = mem.tracking_allocator(&tracking)
	defer com.report_leaks(&tracking)
	defer mem.tracking_allocator_destroy(&tracking)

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
	defer net.close(sock)

	fmt.printfln("Connected to port {}", SERVER_PORT)

	conn := Conn {
		socket = sock,
	}

	rt := thread.create(receiver_thread)
	rt.data = &conn
	rt.init_context = context
	thread.start(rt)

	buf: [4096]byte
	for {
		fmt.print("> ")

		n, read_err := os.read(os.stdin, buf[:])
		if read_err != os.ERROR_NONE || n == 0 {
			break
		}

		sent := 0
		for sent < n {
			written, send_err := net.send_tcp(sock, buf[sent:n])
			if send_err != nil {
				fmt.eprintln("send error:", send_err)
				break
			}
			sent += written
		}
	}

	fmt.println("stdin close - exiting")
}


receiver_thread :: proc(t: ^thread.Thread) {
	conn := (^Conn)(t.data)

	buf: [4096]byte
	for {
		n, err := net.recv_tcp(conn.socket, buf[:])
		if err != nil || n == 0 {
			fmt.eprint("\r\x1b[2K[server closed connection]\n")
            os.exit(0)
		}
		fmt.printf("\r\x1b[2K← %s\n> ", string(buf[:n]))
	}
}
