package day5

import "core:slice"
import "core:fmt"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) -> i128 {
    buttons := make([dynamic]Button)
    input := strings.trim_space(input)
    for button_text in strings.split_iterator(&input, " ") {
        btn, btn_ok := parse_button(button_text)
        if !btn_ok {
            fmt.eprintfln("Failed to parse button from string: %s", button_text)
            return -1
        }
        append(&buttons, btn)
    }
    
    reachable_numbers := make(map[int]struct{})

    it1 := Comb_Iterator(1){ count = len(buttons) }
    for comb in iterate_combs(&it1) {
        new_number := press_buttons(0, buttons[:], comb)
        reachable_numbers[new_number] = {}
    }
    it2 := Comb_Iterator(2){ count = len(buttons) }
    for comb in iterate_combs(&it2) {
        new_number := press_buttons(0, buttons[:], comb)
        reachable_numbers[new_number] = {}
    }
    it3 := Comb_Iterator(3){ count = len(buttons) }
    for comb in iterate_combs(&it3) {
        new_number := press_buttons(0, buttons[:], comb)
        reachable_numbers[new_number] = {}
    }

    sum := 0
    for number in reachable_numbers {
        sum += number
    }
    
    return i128(sum)
}

part2 :: proc(input: string) -> i128 {
    buttons := make([dynamic]Button)
    input := strings.trim_space(input)
    for button_text in strings.split_iterator(&input, " ") {
        btn, btn_ok := parse_button(button_text)
        if !btn_ok {
            fmt.eprintfln("Failed to parse button from string: %s", button_text)
            return -1
        }
        append(&buttons, btn)
    }
    
    reached_numbers := [10000]bool{ 0 = true, 1..<10000 = false }
    for {
        newly_reached_numbers: [10000]bool
        for reached, number in reached_numbers {
            if !reached {
                continue
            }
            for button in buttons {
                new_number := press_button_4digits(number, button)
                newly_reached_numbers[new_number] = true
            }
        }
        new_numbers := newly_reached_numbers & (~reached_numbers)
        if slice.all_of(new_numbers[:], false) {
            break
        }
        reached_numbers |= new_numbers
    }

    sum := 0
    for reached, number in reached_numbers {
        if !reached {
            continue
        }
        sum += number
    }
    return i128(sum)
}
