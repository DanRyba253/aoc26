package day2

import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) -> i128 {
    steps := [?]int{5, 4, 3, 2, 1, 6, 5, 4, 3, 2, 1}
    dist := 0
    for c in input {
        offset: int
        switch c {
        case 'r':
            offset = 5
        case 'o':
            offset = 4
        case 'y':
            offset = 3
        case 'g':
            offset = 2
        case 'b':
            offset = 1
        case 'v':
            offset = 0
        case:
            continue
        }
        dist += steps[(dist %% 6) + offset]
    }
    return i128(dist)
}

part2 :: proc(input: string) -> i128 {
    input := strings.trim_space(input)
    loss := 0
    for c, i in "vbgyo" {
        if strings.index_rune(input, c) != -1 {
            loss = 5 - i 
            break
        }
    }
    return i128(6 * len(input) - loss)
}


