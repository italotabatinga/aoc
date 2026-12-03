package problem

import "core:fmt"
import "core:math"
import "core:sort"
import "core:strconv"
import "core:strings"

import c "common"

run_3 :: proc(p: Problem) -> string {
	if p.num.part == 1 {
		return run_3_1(p)
	} else {
		return run_3_2(p)
	}
}

run_3_1 :: proc(p: Problem) -> string {
	lines := strings.split_lines(p.input)
	size := len(lines[0])

	row_trees := make([]int, size)
	defer delete(row_trees)
	row_trees_count := 0
	tree_map := c.matrix_make(rune, size, size)
	squares_count := 0

	for row, i in lines {
		for position, j in row {
			if position != TREE {
				continue
			}

			for past_tree_pos in row_trees[0:row_trees_count] {
				side_size := j - past_tree_pos

				past_i := i - side_size

				if !c.is_between(past_i, 0, size - 1) {
					continue
				}

				if c.matrix_get(tree_map, past_i, past_tree_pos) == TREE &&
				   c.matrix_get(tree_map, past_i, j) == TREE {
					squares_count += 1
				}
			}

			c.matrix_set(&tree_map, i, j, TREE)
			row_trees[row_trees_count] = j
			row_trees_count += 1
		}

		row_trees_count = 0
	}

	return fmt.aprintf("%v", squares_count)
}

run_3_2 :: proc(p: Problem) -> string {
	lines := strings.split_lines(p.input)
	size := len(lines[0])

	trees := make([]int, size * size)
	defer delete(trees)
	trees_count := 0
	tree_map := c.matrix_make(rune, size, size)
	squares_count := 0

	for row, i in lines {
		for position, j in row {
			if position != TREE {
				continue
			}

			for past_tree_pos in trees[0:trees_count] {
				past_i, past_j := math.divmod(past_tree_pos, size)
				diff_i := i - past_i
				diff_j := j - past_j

				i_a := past_i - diff_j
				j_a := past_j + diff_i

				i_b := i_a + diff_i
				j_b := j_a + diff_j

				if !c.is_between(i_a, 0, size - 1) ||
				   !c.is_between(j_a, 0, size - 1) ||
				   !c.is_between(i_b, 0, size - 1) ||
				   !c.is_between(j_b, 0, size - 1) {
					continue
				}

				if c.matrix_get(tree_map, i_a, j_a) == TREE &&
				   c.matrix_get(tree_map, i_b, j_b) == TREE {
					squares_count += 1
				}
			}

			c.matrix_set(&tree_map, i, j, TREE)
			trees[trees_count] = j + i * size
			trees_count += 1
		}
	}

	return fmt.aprintf("%v", squares_count)
}

@(private = "file")
TREE :: '#'
