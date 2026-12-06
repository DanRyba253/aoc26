package common

import "core:os"
import "core:fmt"
import "core:path/filepath"

Part :: #type proc(input: string)

TIMING :: #config(TIMING, false)
PART :: #config(PART, 1)
INPUT :: #config(INPUT, "input.txt")

run :: proc(part1, part2: Part, $dir: string) {
    when TIMING {
        loaded_input := string(#load(dir+INPUT))
        when PART == 1 {
            part1(loaded_input)
        } else when PART == 2 {
            part2(loaded_input)
        } else {
            fmt.eprintfln("Timing mode error: PART=%d", PART)
        }
        return
    }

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

    input_file_idx, input_ok := pick(txt_files_base[:], "Choose input file:")
    if !input_ok {
        return
    }

    input, input_err := os.read_entire_file(txt_files[input_file_idx], context.allocator)
    if input_err != nil {
        fmt.eprintfln("Error: %v", input_err)
        return
    }

    part, part_ok := pick(parts[:], "Choose part:")
    if !part_ok {
        return
    }

    if part == 0 {
        part1(string(input))
    }
    if part == 1 {
        part2(string(input))
    }
}
