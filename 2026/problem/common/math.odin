package common

is_between :: proc(x, a, b: int) -> bool {
	return x >= a && x <= b
}
