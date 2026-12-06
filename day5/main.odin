package day5

import "core:fmt"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) {
    buttons := parse_buttons(input)
    reached_numbers: [10000]bool
    reached_numbers[0] = true
    buf1, buf2: [dynamic; 10000]int
    numbers_to_visit := &buf1
    append(numbers_to_visit, 0)
    new_numbers := &buf2
    sum := 0

    for _ in 0..<3 {
        resize(new_numbers, 0)
        for number in numbers_to_visit {
            for button in buttons {
                new_number := press_button(number, button)
                if new_number <= 9999 && !reached_numbers[new_number] {
                   reached_numbers[new_number] = true
                   sum += new_number
                   append(new_numbers, new_number)
                }
            }
        }
        temp := new_numbers
        new_numbers = numbers_to_visit
        numbers_to_visit = temp
    }

    fmt.println(sum)
}

part2 :: proc(input: string) {
    buttons := parse_buttons(input)
    reached_numbers: [10000]bool
    reached_numbers[0] = true
    buf1, buf2: [dynamic; 10000]int
    numbers_to_visit := &buf1
    append(numbers_to_visit, 0)
    new_numbers := &buf2
    sum := 0

    for len(numbers_to_visit) > 0 {
        resize(new_numbers, 0)
        for number in numbers_to_visit {
            for button in buttons {
                new_number := press_button(number, button)
                if new_number <= 9999 && !reached_numbers[new_number] {
                   reached_numbers[new_number] = true
                   sum += new_number
                   append(new_numbers, new_number)
                }
            }
        }
        temp := new_numbers
        new_numbers = numbers_to_visit
        numbers_to_visit = temp
    }

    fmt.println(sum)
}
