package problem

import "core:os"

ProblemNum :: struct {
	day:  int,
	part: int,
}

Problem :: struct {
	num:        ProblemNum,
	is_example: bool,
	input:      string,
	file:       ^os.File,
}

run :: proc(p: Problem) -> string {
	switch p.num.day {
	case 1:
		return run_1(p)
	case:
		return "error, problem not found"
	}
}
