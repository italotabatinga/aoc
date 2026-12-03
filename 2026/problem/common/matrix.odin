package common

import "core:fmt"

Matrix :: struct($T: typeid) {
	rows: int,
	cols: int,
	data: []T,
}

matrix_make :: proc($T: typeid, rows, cols: int, allocator := context.allocator) -> Matrix(T) {
	return Matrix(T){rows = rows, cols = cols, data = make([]T, rows * cols, allocator)}
}

matrix_delete :: proc(m: Matrix($T), allocator := context.allocator) {
	delete(m.data, allocator)
}

matrix_get :: proc(m: Matrix($T), r, c: int) -> T {
	return m.data[r * m.cols + c]
}

matrix_set :: proc(m: ^Matrix($T), r, c: int, val: T) {
	m.data[r * m.cols + c] = val
}

// // Example
// main :: proc() {
// 	mat := matrix_make(f32, 3, 4)
// 	defer matrix_delete(mat)

// 	matrix_set(&mat, 1, 2, 42.5)
// 	fmt.println("Value at (1, 2):", matrix_set(mat, 1, 2))
// }
