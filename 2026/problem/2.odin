package problem

import "core:fmt"
import "core:math"
import "core:sort"
import "core:strconv"
import "core:strings"

run_2 :: proc(p: Problem) -> string {
	if p.num.part == 1 {
		return run_2_1(p)
	} else {
		return run_2_2(p)
	}
}

run_2_1 :: proc(p: Problem) -> string {
	// roygbv roygbv
	curr := 'r'
	traveled := 0

	lines := strings.split_lines(p.input)
	for instruction in lines[0] {
		curr_pos := get_pos(curr)
		next_pos := get_pos(instruction)
		traveled += calc_traveled(curr_pos, next_pos)
		curr = instruction
	}

	return fmt.aprintf("%v", traveled)
}

run_2_2 :: proc(p: Problem) -> string {
	// roygbv
	counters := [6]int{0, 0, 0, 0, 0, 0}

	lines := strings.split_lines(p.input)
	for instruction in lines[0] {
		pos := get_pos(instruction)
		counters[pos] += 1
	}

	traveled := counters[0] * 6
	curr := 0
	#reverse for counter, i in counters {
		if counter == 0 || i == 0 {
			continue
		}
		if curr != i {
			traveled += calc_traveled(curr, i)
			curr = i
		}

		traveled += (counter - 1) * 6
	}

	return fmt.aprintf("%v", traveled)
}

@(private = "file")
get_pos :: proc(r: rune) -> int {
	switch r {
	case 'r':
		return 0
	case 'o':
		return 1
	case 'y':
		return 2
	case 'g':
		return 3
	case 'b':
		return 4
	case 'v':
		return 5
	}

	return -1000
}

@(private = "file")
calc_traveled :: proc(curr, next: int) -> int {
	diff := next - curr
	if diff > 0 {
		return diff
	} else {
		return 6 + diff
	}
}
