package main

import "base:runtime"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strconv"
import "core:strings"
import "core:time"

import "problem"

main :: proc() {
	args := os.args
	if len(args) < 2 {
		fmt.eprintfln("Usage: aoc [command] [flags]")
		os.exit(1)
	}

	command := args[1]
	switch command {
	case "validate":
		validate()
	case "run":
		run(args[1:])
	case:
		help()

	}
}

validate :: proc() {
	bytes, _ := os.read_entire_file_from_path("validation.txt", context.allocator)
	validations := strings.split_lines(string(bytes))
	elapsed_acc: time.Duration = 0

	for validation in validations {
		parts, _ := strings.split_n(validation, " ", 2)
		if len(parts) != 2 {
			continue
		}
		num_str, expected := parts[0], parts[1]

		num: problem.ProblemNum
		parse_num(&num, num_str)
		fmt.printf("%v.%v.", num.day, num.part)

		p, _ := problem_init(num, false)
		fmt.printf("..")

		start := time.tick_now()
		got := problem.run(p)
		elapsed := time.tick_since(start)
		elapsed_acc += elapsed

		if got == expected {
			fmt.printfln("✅")
		} else {
			fmt.printfln("❌ == expected %v, got %v", expected, got)
		}
	}

	fmt.printfln("\nCalculated in %v", elapsed_acc)
}

run :: proc(args: []string) {
	Options :: struct {
		problem_num: problem.ProblemNum `args:"pos=0,required,name=num" usage:"Problem number, as 1.1"`,
		is_example:  bool `args:"name=example" usage:"This runs the example input"`,
	}
	opt: Options
	style: flags.Parsing_Style = .Odin

	flags.register_type_setter(my_custom_type_setter)
	flags.parse_or_exit(&opt, args, style)

	p, e := problem_init(opt.problem_num, opt.is_example)
	if e != nil {
		fmt.println("Error to parse %v: %v", opt, e)
	}

	start := time.tick_now()
	result := problem.run(p)
	elapsed := time.tick_since(start)
	fmt.printfln("Result for %v.%v: %v", p.num.day, p.num.part, result)
	fmt.printfln("Calculated in %v", elapsed)
}

help :: proc() {
	fmt.printfln("help!")
}

my_custom_type_setter :: proc(
	data: rawptr,
	data_type: typeid,
	unparsed_value: string,
	args_tag: string,
) -> (
	error: string,
	handled: bool,
	alloc_error: runtime.Allocator_Error,
) {
	if data_type == problem.ProblemNum {
		handled = true
		ptr := cast(^problem.ProblemNum)data

		error = parse_num(ptr, unparsed_value)
	}

	return
}

parse_num :: proc(p: ^problem.ProblemNum, unparsed: string) -> (e: string) {
	res, err := strings.split_n(unparsed, ".", 2)
	if err != nil {
		e = "split allocator error"
		return
	}

	switch len(res) {
	case 2:
		day, is_day_ok := strconv.parse_int(res[0], 10)
		part, is_part_ok := strconv.parse_int(res[1], 10)

		if !is_day_ok || !is_part_ok || (part != 1 && part != 2) {
			e = parse_error(unparsed)
			return
		}
		p.day = day
		p.part = part
	case:
		e = parse_error(unparsed)
		return
	}

	return
}

parse_error :: proc(unparsed: string) -> string {
	return fmt.aprintf("Unexpected value %v. Use the form <day>.<part>", unparsed)
}

ProblemError :: union #shared_nil {
	runtime.Allocator_Error,
	os.Error,
	Error,
}

Error :: enum {
	None,
	UnexpectedError,
}

problem_init :: proc(
	num: problem.ProblemNum,
	is_example: bool,
) -> (
	p: problem.Problem,
	err: ProblemError,
) {
	b := strings.builder_make()
	defer strings.builder_destroy(&b)

	p.is_example = is_example
	p.num = num

	possible_filenames := [?]string {
		fmt.aprintf("%v.%v", num.day, num.part),
		fmt.aprintf("%v", num.day),
	}

	byte_input: []byte
	path: string
	for filename in possible_filenames {
		strings.builder_reset(&b)
		strings.write_string(&b, filename)
		if is_example {
			strings.write_string(&b, "_example")
		}
		strings.write_string(&b, ".txt")
		tentative_filename := strings.to_string(b)

		path, _ := filepath.join({"input", tentative_filename})

		p.file, err = os.open(path)
		if err == nil {
			byte_input, err = os.read_entire_file_from_file(p.file, context.allocator)
			if err == nil {
				p.input = string(byte_input)
				return
			}
		}
	}

	return
}
