package day3

import "core:strings"
import "core:fmt"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) -> i128 {
    squares := 0
    input_width := strings.index_byte(input, '\n')
    input_height := len(input) / (input_width + 1)
    for left in 0..<input_width - 1 {
        for right in left + 1..<input_width {
            for top in 0..<input_height - right + left {
                bottom := top + right - left
                x0y0 := top * (input_width + 1) + left
                x1y0 := top * (input_width + 1) + right
                x0y1 := bottom * (input_width + 1) + left
                x1y1 := bottom * (input_width + 1) + right
                if input[x0y0] == '#' &&
                   input[x1y0] == '#' &&
                   input[x0y1] == '#' &&
                   input[x1y1] == '#' {
                    squares += 1
                }
            }
        }
    }
    return i128(squares)
}

Input :: struct {
    text: string,
    width: int,
    height: int
}

tree_at :: proc(input: Input, v: [2]int) -> bool {
    return v.x >= 0 &&
           v.x < input.width &&
           v.y >= 0 &&
           v.y < input.height &&
           input.text[v.y * (input.width + 1) + v.x] == '#'
}

part2 :: proc(input_text: string) -> i128 {
    squares := 0
    input_width := strings.index_byte(input_text, '\n')
    input_height := len(input_text) / (input_width + 1)
    input := Input{
        text = input_text,
        width = input_width,
        height = input_height
    }

    for x0 in 0..<input_width - 1 {
        for y0 in 0..<input_height - 1 {
            r0 := [2]int{x0, y0}
            if !tree_at(input, r0) {
                continue
            }
            
            for x1 in x0 + 1..<input_width {
                for y1 in y0..<input_height {
                    r1 := [2]int{x1, y1}
                    if !tree_at(input, r1) {
                        continue
                    }
                    v1 := r1 - r0
                    v2 := [2]int{-v1.y, v1.x}
                    r2 := r0 + v2
                    if !tree_at(input, r2) {
                        continue
                    }
                    r3 := r2 + v1
                    if !tree_at(input, r3) {
                        continue
                    }
                    squares += 1
                }
            }
        } 
    }
    return i128(squares)
}


