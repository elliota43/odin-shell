package lexer

import "core:fmt"
Lexer :: struct {
	src: string,
	pos: int,
}

at_end :: proc(l: ^Lexer) -> bool {
	return l.pos >= len(l.src)
}

peek :: proc(l: ^Lexer) -> byte {
	return 0 if at_end(l) else l.src[l.pos]
}

is_blank :: proc(b: byte) -> bool {
	return b == ' ' || b == '\t'
}

is_meta :: proc(b: byte) -> bool {
	switch b {
	case '|', '&', ';', '<', '>', '(', ')', '\n':
		return true
	}
	return false
}

next_token :: proc(l: ^Lexer) -> Token {
	for !at_end(l) && is_blank(peek(l)) {
		l.pos += 1
	}

	if at_end(l) {return Token{kind = .EOF}}

	switch peek(l) {
	case '\n':
		l.pos += 1
		return Token{kind = .Newline}
	case '|':
		l.pos += 1
		return Token{kind = .Pipe}
	case '&':
		l.pos += 1
		return Token{kind = .Amp}
	case ';':
		l.pos += 1
		return Token{kind = .Semicolon}
	case '<':
		l.pos += 1
		return Token{kind = .Less}
	case '>':
		l.pos += 1
		return Token{kind = .Greater}

	case '(':
		l.pos += 1
		return Token{kind = .Lparen}
	case ')':
		l.pos += 1
		return Token{kind = .Rparen}
	}

	return read_word(l)
}

read_word :: proc(l: ^Lexer) -> Token {
	segments: [dynamic]Segment

	for !at_end(l) {
		b := peek(l)
		if is_blank(b) || is_meta(b) {break}

		switch b {
		case '\'':
			l.pos += 1
			start := l.pos
			for !at_end(l) && peek(l) != '\'' {l.pos += 1}
			text := l.src[start:l.pos]
			if !at_end(l) {l.pos += 1} 	// closing '
			// else: unterminated quote, need more input
			append(&segments, Segment{text = text, quote = .Single})

		case '"':
			l.pos += 1
			start := l.pos
			for !at_end(l) && peek(l) != '"' {l.pos += 1}
			text := l.src[start:l.pos]
			if !at_end(l) {l.pos += 1}
			append(&segments, Segment{text = text, quote = .Double})

		case:
			// read until a quote, blank or metachar
			start := l.pos
			for !at_end(l) {
				c := peek(l)
				if is_blank(c) || is_meta(c) || c == '\'' || c == '"' {
					break
				}
				l.pos += 1
			}
			append(&segments, Segment{text = l.src[start:l.pos], quote = .None})
		}
	}

	return Token{kind = .Word, segments = segments[:]}
}


print_tokens :: proc(l: ^Lexer) {
	for {
		tok := next_token(l)
		if tok.kind == .EOF {break}

		if tok.kind == .Word {
			fmt.printf("WORD")
			for seg in tok.segments {
				fmt.printf(" [%v %q]", seg.quote, seg.text)
			}
			fmt.println()
		} else {
			fmt.printfln("%v", tok.kind)
		}
	}
}
