package main

import "core:fmt"
import "core:os"
import "lexer"

Ctx :: struct {
	keep_running: bool,
	buf:          [dynamic]byte,
}

init_ctx :: proc(ctx: ^Ctx) {
	ctx.keep_running = true
	ctx.buf = make([dynamic]byte, 4096)
}

free_ctx :: proc(ctx: ^Ctx) {
	delete(ctx.buf)
	ctx.keep_running = false
}

repl_loop :: proc(ctx: ^Ctx) {
	for ctx.keep_running {
		fmt.print("$ ")
		n, err := os.read(os.stdin, ctx.buf[:])
		if err != nil {
			fmt.eprintfln("error reading: %v", err)
			ctx.keep_running = false
		}

		str := string(ctx.buf[:n])
		if len(str) > 0 && str[len(str) - 1] == '\n' {
			str = str[:len(str) - 1]
		}

		lex := lexer.Lexer {
			src = str,
		}
		lexer.print_tokens(&lex)
	}
}

main :: proc() {

	ctx := new(Ctx)
	defer free_ctx(ctx)
	init_ctx(ctx)

	repl_loop(ctx)
}
