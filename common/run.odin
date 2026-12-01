package common

import "core:os"
import "core:fmt"
import "core:path/filepath"

Part :: #type proc(input: string) -> i128

run :: proc(part1: Part, part2: Part, $dir: string) {
    txt_files, txt_err := filepath.glob(dir + "*.txt")
    if txt_err != nil {
        fmt.eprintfln("Error: %v", txt_err)
        return
    }
    if len(txt_files) == 0 {
        fmt.eprintln("No input files detected (*.txt)")
        return
    }

    parts: [dynamic; 2]string
    if part1 != nil {
        append(&parts, "Part 1")
    }
    if part2 != nil {
        append(&parts, "Part 2")
    }
    if len(parts) == 0 {
        fmt.eprintln("No parts implemented")
        return
    }

    txt_files_base := make([dynamic]string)
    for txt_file in txt_files {
        append(&txt_files_base, filepath.base(txt_file))
    }

    input_file_base, input_ok := pick(txt_files_base[:], "Choose input file:")
    if !input_ok {
        return
    }

    input_file, input_file_err := filepath.join({ dir, input_file_base }, context.allocator)
    if input_file_err != nil {
        fmt.eprintfln("Error: %v", input_file_err)
        return
    }

    input, input_err := os.read_entire_file(input_file, context.allocator)
    if input_err != nil {
        fmt.eprintfln("Error: %v", input_err)
        return
    }

    part, part_ok := pick(parts[:], "Choose part:")
    if !part_ok {
        return
    }

    result: i128
    if part == "Part 1" {
        result = part1(string(input))
    }
    if part == "Part 2" {
        result = part2(string(input))
    }
    fmt.printfln("Result: %v", result)
}
