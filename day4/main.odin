package day4

import "core:fmt"
import "core:slice"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

color_to_idx :: proc(c: u8) -> (idx: int) {
    switch c {
    case 'r':
        idx = 0
    case 'o':
        idx = 1
    case 'y':
        idx = 2
    case 'g':
        idx = 3
    case 'b':
        idx = 4
    case 'v':
        idx = 5
    case:
        idx = 6 // invalid color
    }
    return
}

instr_count_lower_bound :: proc(line: string) -> (result: int) {
    colors: [7]bool
    for c in transmute([]u8)line {
        colors[color_to_idx(c)] = true
    }
    for color in colors[:6] {
        if color {
            result += 1
        } 
    }
    result = max(result, 1)
    return
}

part1 :: proc(input: string) {
    input := input
    total_instructions := 0
    next_line: for line in strings.split_lines_iterator(&input) {
        instr_count := instr_count_lower_bound(line)
        next_instr_count: for ; instr_count < len(line); instr_count += 1 {
            color_buf := [8]u8{0..<8 = '?'}
            colors := color_buf[:instr_count]
            for chunk_start := 0; chunk_start < len(line); chunk_start += instr_count {
                for i in 0..<min(len(line) - chunk_start, instr_count) {
                    new_color := line[chunk_start + i]
                    if new_color == '?' {
                        continue
                    }
                    old_color := colors[i]
                    if old_color == '?' || old_color == new_color {
                        colors[i] = new_color
                        continue
                    }
                    continue next_instr_count
                }
            }
            total_instructions += instr_count
            continue next_line
        }
        total_instructions += len(line)
    }
    fmt.println(total_instructions)
}

part2 :: proc(input: string) {
    barcode_arr := make([dynamic]u8)
    input := input
    for line in strings.split_lines_iterator(&input) {
        append(&barcode_arr, line)
    }
    barcode := string(barcode_arr[:])
    color_buf := make([dynamic]u8, len(barcode))
    instr_count := instr_count_lower_bound(barcode)
    next_instr_count: for ; instr_count < len(barcode); instr_count += 1 {
        colors := color_buf[:instr_count]
        slice.fill(colors, '?')
        for chunk_start := 0; chunk_start < len(barcode); chunk_start += instr_count {
            for i in 0..<min(len(barcode) - chunk_start, instr_count) {
                new_color := barcode[chunk_start + i]
                if new_color == '?' {
                    continue
                }
                old_color := colors[i]
                if old_color == '?' || old_color == new_color {
                    colors[i] = new_color
                    continue
                }
                continue next_instr_count
            }
        }
        fmt.println(instr_count)
        return
    }
    fmt.println(len(barcode))
}


