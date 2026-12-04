package problem

import "core:fmt"
import "core:math"
import "core:sort"
import "core:strconv"
import "core:strings"

import c "common"

run_4 :: proc(p: Problem) -> string {
	if p.num.part == 1 {
		return run_4_1(p)
	} else {
		return run_4_2(p)
	}
}

run_4_1 :: proc(p: Problem) -> string {
	total_instructions := 0
	for line in strings.split_lines(p.input) {
		instruction_len := find_shortest_instruction_len(line)
		total_instructions += instruction_len
	}
	return fmt.aprintf("%v", total_instructions)
}

run_4_2 :: proc(p: Problem) -> string {
	no_new_lines, _allocated := strings.remove_all(p.input, "\n")
	return fmt.aprintf("%v", find_shortest_instruction_len(no_new_lines))
}

@(private = "file")
find_shortest_instruction_len :: proc(s: string) -> int {
	instruction_len := 1
	for instruction_len < len(s) {
		instruction := transmute([]u8)strings.clone(s[:instruction_len])
		defer delete(instruction)

		found := true
		for color, i in s[instruction_len:] {
			i_color := instruction[i % instruction_len]

			if color == ANY_COLOR {
				continue
			} else if i_color == ANY_COLOR {
				instruction[i % instruction_len] = u8(color)
				continue
			}

			if rune(i_color) != color {
				found = false
				break
			}
		}

		if found {
			break
		}

		instruction_len += 1
	}

	return instruction_len
}

@(private = "file")
ANY_COLOR :: '?'
