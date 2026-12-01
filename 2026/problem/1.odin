package problem

import "core:fmt"
import "core:sort"
import "core:strconv"
import "core:strings"

MAX_POS :: 1000

run_1 :: proc(p: Problem) -> string {
	counters := [MAX_POS]int{}
	order := [?]int{-1, -1, -1}

	lines := strings.split_lines(p.input)
	for line in lines {
		v, _ := strconv.parse_int(line, 10)

		assert(v < MAX_POS)
		counters[v - 1] += 1
	}

	for v, i in counters {
		if v == 0 {
			continue
		}

		if order[0] == -1 {
			order[0] = i + 1
			continue
		} else if order[1] == -1 {
			a := counters[order[0] - 1]
			if p.num.part == 1 {
				if v >= a {
					order[1] = order[0]
					order[0] = i + 1
				} else {
					order[1] = i + 1
				}
			} else {
				if v <= a {
					order[1] = order[0]
					order[0] = i + 1
				} else {
					order[1] = i + 1
				}
			}
			continue
		} else if order[2] == -1 {
			a, b := counters[order[0] - 1], counters[order[1] - 1]
			if p.num.part == 1 {
				if v >= a {
					order[2] = order[1]
					order[1] = order[0]
					order[0] = i + 1
				} else if v >= b {
					order[2] = order[1]
					order[1] = i + 1
				} else {
					order[2] = i + 1
				}
			} else {
				if v <= a {
					order[1] = order[0]
					order[0] = i + 1
				} else if v <= b {
					order[2] = order[1]
					order[1] = i + 1
				} else {
					order[2] = i + 1
				}
			}
			continue
		}

		a, b, c := counters[order[0] - 1], counters[order[1] - 1], counters[order[2] - 1]

		if p.num.part == 1 {
			if v >= a {
				order[2] = order[1]
				order[1] = order[0]
				order[0] = i + 1
			} else if v >= b {
				order[2] = order[1]
				order[1] = i + 1
			} else if v >= c {
				order[2] = i + 1
			}
		} else {
			if v <= a {
				order[2] = order[1]
				order[1] = order[0]
				order[0] = i + 1
			} else if v <= b {
				order[2] = order[1]
				order[1] = i + 1
			} else if v <= c {
				order[2] = i + 1
			}
		}
	}

	a, b, c := order[0], order[1], order[2]

	return fmt.aprintf("%v", a * b * c)
}
