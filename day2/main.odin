package day2

import "core:fmt"
import "core:simd"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) {
    input := transmute([]i8)(strings.trim_right_space(input))
    for &c in input {
        switch c {
        case 'r':
            c = 0
        case 'o':
            c = 1
        case 'y':
            c = 2
        case 'g':
            c = 3
        case 'b':
            c = 4
        case 'v':
            c = 5
        }
    }
    sum: int = 0
    first: i8 = 0
    for len(input) >= 16 {
        bs := simd.from_slice(#simd[16]i8, input[:16])
        temp := simd.replace(bs, 15, first)
        first = simd.extract(bs, 15)
        as := simd.lanes_rotate_right(temp, 1)
        diff := bs - as
        mask := simd.lanes_le(diff, 0)
        steps := simd.select(mask, diff + 6, diff)
        sum += int(simd.reduce_add_ordered(steps))
        input = input[16:]
    }
    for c in input {
        diff := c - first
        first = c
        if diff <= 0 {
            diff += 6
        }
        sum += int(diff)
    }
    fmt.println(sum)
}

part2 :: proc(input: string) {
    input := strings.trim_space(input)
    loss := 0
    for c, i in "oygbv" {
        if strings.index_rune(input, c) != -1 {
            loss = 5 - i 
            break
        }
    }
    fmt.println(6 * len(input) - loss)
}


