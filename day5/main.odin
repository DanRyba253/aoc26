package day5

import "core:slice"
import "core:fmt"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

Button_Type :: enum {
    Append,
    Mult,
    Div,
    Replace,
    Octal,
    Backspace,
}

Button :: struct {
    type: Button_Type,
    a: int,
    b: int,
}

is_digit :: proc(c: u8) -> bool {
    return c >= '0' && c <= '9'
}

get_digit :: proc(c: u8) -> int {
    return int(c - '0')
}

parse_button :: proc(button_text: string) -> (btn: Button, ok: bool) {
    // strip '[' and ']'
    button_text := button_text[1:len(button_text) - 1]

    // append
    if len(button_text) == 1 && is_digit(button_text[0]) {
        btn.type = .Append
        btn.a = get_digit(button_text[0])
        ok = true
        return
    }

    // mult and div
    if len(button_text) == 2 &&
       (button_text[0] == '*' || button_text[0] == '/') &&
       is_digit(button_text[1])
    {
        if button_text[0] == '*' {
            btn.type = .Mult
        } else {
            btn.type = .Div
        }
        btn.a = get_digit(button_text[1])
        ok = true
        return
    }

    // replace
    if len(button_text) == 4 &&
       is_digit(button_text[0]) &&
       button_text[1:3] == "->" &&
       is_digit(button_text[3])
    {
        btn.type = .Replace
        btn.a = get_digit(button_text[0])
        btn.b = get_digit(button_text[3])
        ok = true
        return
    }

    // octal
    if button_text == "oct" {
        btn.type = .Octal
        ok = true
        return
    }

    // backspace
    if button_text == "bksp" {
        btn.type = .Backspace
        ok = true
        return
    }
    
    return
}

Comb_Iterator :: struct($N: int) {
    comb: [N]int,
    count: int,
    should_increment: bool,
}

iterate_combs :: proc(it: ^Comb_Iterator($N)) -> (next_comb: []int, ok: bool) {
    next_comb = it.comb[:]
    if !it.should_increment {
        ok = true
        it.should_increment = true
        return
    }
    i := 0
    for {
        if i >= N {
            return
        }
        it.comb[i] = (it.comb[i] + 1) % it.count
        if it.comb[i] == 0 {
            i += 1
            continue
        }
        ok = true
        return
    }
}

press_button :: proc(old: int, btn: Button) -> (new: int) {
    switch btn.type {
    case .Append:
        new = old * 10 + btn.a
    case .Mult:
        new = old * btn.a
    case .Div:
        new = old / btn.a
    case .Replace:
        if btn.a == 0 && old == 0 {
            new = btn.b
        } else {
            old := old
            multiplier := 1
            for old > 0 {
                old_digit := old % 10
                old /= 10
                new_digit := old_digit == btn.a ? btn.b : old_digit
                new += new_digit * multiplier
                multiplier *= 10
            }
        }
    case .Octal:
        old := old
        multiplier := 1
        for old > 0 {
            digit := old % 8
            old /= 8
            new += digit * multiplier
            multiplier *= 10
        }
    case .Backspace:
        new = old / 10
    }
    return new
}

press_buttons :: proc(old: int, buttons: []Button, comb: []int) -> (new: int) {
    new = old
    for i in comb {
        new = press_button(new, buttons[i])
    }
    return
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

press_button_4digits :: proc(old: int, btn: Button) -> (new: int) {
    new = press_button(old, btn)
    if new > 9999 {
        new = old
    }
    return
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
