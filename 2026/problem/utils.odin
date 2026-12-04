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
	case 2:
		return run_2(p)
	case 3:
		return run_3(p)
	case 4:
		return run_4(p)
	case:
		return "error, problem not found"
	}
}
