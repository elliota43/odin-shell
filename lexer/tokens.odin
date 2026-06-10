package lexer

Quote :: enum {
	None,
	Single,
	Double,
}

Segment :: struct {
	text:  string,
	quote: Quote,
}

Token_Kind :: enum {
	EOF,
	Newline,
	Word,
	Pipe, // |
	Amp, // &
	Semicolon,
	Less,
	Greater,
	Lparen,
	Rparen,
}

Token :: struct {
	kind:     Token_Kind,
	segments: []Segment,
}
