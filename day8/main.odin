package day8

import "core:math"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

get_word_after_colon :: proc(input: ^string) -> string {
    line, _ := strings.split_lines_iterator(input)
    colon_idx := strings.index_byte(line, ':')
    return line[colon_idx + 2: ]
}

get_int_after_colon :: proc(input: ^string) -> int {
    word := get_word_after_colon(input)
    n, _ := strconv.parse_int(word, 10)
    return n
}

part1 :: proc(input: string) {
    input := input
    seed := get_word_after_colon(&input)
    start := get_int_after_colon(&input)
    length := get_int_after_colon(&input)
    
    str := make([dynamic]u8)
    append(&str, seed)
    step := 1
    for len(str) < start - 1 + length {
        sub_str := str[step - 1: step - 1 + step]
        #reverse for c in sub_str {
            append(&str, c)
        }
        step += 1
    }

    pass_password_word := string(str[start - 1: start - 1 + length])
    fmt.println(pass_password_word)
}

previous_index :: proc(seed_len: int, idx: int) -> int {
    ext_idx := idx - seed_len + 1
    assert(ext_idx > 0)
    last_step := (int(math.sqrt(f64(8*ext_idx - 7))) + 1) / 2
    added_before_last_step := (last_step - 1) * last_step / 2
    idx_in_last_step := ext_idx - added_before_last_step
    reverse_idx_in_last_step := last_step - idx_in_last_step
    return last_step - 1 + reverse_idx_in_last_step
}

part2 :: proc(input: string) {
    input := input
    seed := get_word_after_colon(&input)
    start := get_int_after_colon(&input) + 100000000000000
    length := get_int_after_colon(&input)
    for i in start - 1..<start - 1 + length {
        j := i
        for j >= len(seed) {
            j = previous_index(len(seed), j)
        }
        fmt.printf("%c", seed[j])
    }
    fmt.println()
}

