package day1

import "../common"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:fmt"

main :: proc() {
    common.run(part1, part2, #directory)
}

get_id_counts :: proc(input: string) -> []slice.Map_Entry(int, int) {
    input := input
    counts := make(map[int]int)
    defer delete(counts)
    for line in strings.split_lines_iterator(&input) {
        n, n_ok := strconv.parse_int(line, 10)
        if !n_ok {
            fmt.eprintfln("Failed to parse the number: %s", line)
            continue
        }
        counts[n] += 1
    }
    entries, _ := slice.map_entries(counts)
    return entries
}

value_descending :: proc(a, b: slice.Map_Entry(int, int)) -> bool {
    return b.value < a.value
}

part1 :: proc(input: string) -> i128 {
    id_counts := get_id_counts(input)
    slice.sort_by(id_counts, value_descending)
    return i128(id_counts[0].key * id_counts[1].key * id_counts[2].key)
}

value_ascending :: proc(a, b: slice.Map_Entry(int, int)) -> bool {
    return a.value < b.value
}

part2 :: proc(input: string) -> i128 {
    id_counts := get_id_counts(input)
    slice.sort_by(id_counts, value_ascending)
    return i128(id_counts[0].key * id_counts[1].key * id_counts[2].key)
}


