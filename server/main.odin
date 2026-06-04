package server

import "core:os"
import "core:fmt"
import "core:mem"
import "core:net"
import "core:thread"

import com "../common"

Client :: struct {
	socket:   net.TCP_Socket,
	endpoint: net.Endpoint,
}

main :: proc() {
	tracking: mem.Tracking_Allocator
	mem.tracking_allocator_init(&tracking, context.allocator)
	context.allocator = mem.tracking_allocator(&tracking)
	defer com.report_leaks(&tracking)
	defer mem.tracking_allocator_destroy(&tracking)

	endpoint := net.Endpoint {
		port    = 8000,
		address = net.IP4_Loopback,
	}

	listener, listen_err := net.listen_tcp(endpoint)
	if listen_err != nil {
		fmt.eprintln("listen error: %s", listen_err)
		os.exit(1)
	}
	defer net.close(listener)

	fmt.printfln("listening on port %v", endpoint.port)
	
	for {
		client_socket, client_endpoint, accept_err := net.accept_tcp(listener)
		if accept_err != nil {
			fmt.printfln("%s", accept_err)
		}

		c := new(Client)
		c.socket = client_socket
		c.endpoint = client_endpoint

		t := thread.create(handleClient)
		t.data = c
		t.init_context = context
		thread.start(t)
	}
}

handleClient :: proc(t: ^thread.Thread) {
	c := (^Client)(t.data)

	defer {
		fmt.printfln("[%v] disconnected", c.endpoint)
		net.close(c.socket)
		free(c)
	}

	fmt.printfln("[%v] connected", c.endpoint)

	buf: [4096]byte
	for {
		bytes_read, recv_err := net.recv_tcp(c.socket, buf[:])

		if recv_err != nil || bytes_read == 0 {break}

		fmt.printfln("[%v] recv %d bytes: %s", c.endpoint, bytes_read, string(buf[:bytes_read]))

		sent: int 
		for sent < bytes_read {
			n, send_err := net.send_tcp(c.socket, buf[sent:bytes_read])
			if send_err != nil {
				fmt.printfln("[%v] send error: %v", c.endpoint, send_err)
				return
			}
			sent += n
		}
	}
}
