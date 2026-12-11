package day11

import "core:sort"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:slice"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) {
    input := input
    acc := 2026
    for line in strings.split_lines_iterator(&input) {
        instr := parse_instr(line)
        acc = execute_instr(acc, instr)
    }
    fmt.println(acc)
}

part2 :: proc(input: string) {
    input := input
    instrs := make([dynamic]Instr)
    for line in strings.split_lines_iterator(&input) {
        instr := parse_instr(line)
        append(&instrs, instr)
    }

    buf1 := make(#soa[dynamic]Range)
    reserve(&buf1, 200000)
    buf2 := make(#soa[dynamic]Range)
    reserve(&buf2, 200000)
    old_ranges := &buf1
    new_ranges := &buf2

    append(old_ranges, {start = 2026, length = 1})

    #reverse for instr in instrs {
        clear(new_ranges)
        for old_range in old_ranges {
            reverse_instr(old_range, instr, new_ranges)
        }
        merge_ranges(new_ranges)
        old_ranges, new_ranges = new_ranges, old_ranges
    }

    count := 0
    for range in old_ranges {
        count += range.length
    }
    fmt.println(count)
}

Instr_Type :: enum {
    Add, Sub
}

Cond_Type :: enum {
    Any, None, LT, GT
}

Cond :: struct {
    type: Cond_Type,
    value: int,
}

Instr :: struct {
    type: Instr_Type,
    value: int,
    cond: Cond,
}

Range :: struct {
    start: int,
    length: int,
}

parse_instr :: proc(line: string) -> (instr: Instr) {
    line := line[6:]
    word, _ := strings.split_by_byte_iterator(&line, ' ')
    if word == "acc" {
        instr.type = .Add
        line = line[2:]
        value_str, _ := strings.split_by_byte_iterator(&line, ' ')
        instr.value, _ = strconv.parse_int(value_str, 10)
        line = strings.trim_left_space(line)
        if line == "" {
            return
        }
    } else {
        instr.type = .Sub
        instr.value, _ = strconv.parse_int(word, 10)
        line = line[5:]
        line = strings.trim_left_space(line)
        if line == "" {
            return
        }
    }
    line = line[7:]
    if line[0] == '<' {
        instr.cond.type = .LT
    } else {
        instr.cond.type = .GT
    }
    line = line[2:]
    instr.cond.value, _ = strconv.parse_int(line, 10)
    return
}

execute_instr :: proc(acc: int, instr: Instr) -> int {
    acc := acc
    #partial switch instr.cond.type {
    case .LT:
        if acc >= instr.cond.value {
            return acc
        }
    case .GT:
        if acc <= instr.cond.value {
            return acc
        }
    }
    switch instr.type {
    case .Add:
        acc += instr.value
    case .Sub:
        acc = instr.value - acc
    }
    return acc
}

opposite_cond :: proc(cond: Cond) -> (opp: Cond) {
    switch cond.type {
    case .Any:
        opp.type = .None
    case .None:
        opp.type = .Any
    case .LT:
        opp.type = .GT
        opp.value = cond.value - 1
    case .GT:
        opp.type = .LT
        opp.value = cond.value + 1
    }
    return
}

reverse_instr :: proc(range: Range, instr: Instr, ranges: ^#soa[dynamic]Range) {
    non_passing := passing_subrange(range, opposite_cond(instr.cond))
    if non_passing.length > 0 {
        append(ranges, non_passing)
    }
    
    range := range
    switch instr.type {
    case .Add:
        range.start = range.start - instr.value
    case .Sub:
        range.start = instr.value - range.start - range.length + 1
    }

    passing := passing_subrange(range, instr.cond)
    if passing.length > 0 {
        append(ranges, passing)
    }
}

passing_subrange :: proc(range: Range, cond: Cond) -> (passing: Range) {
    #partial switch cond.type {
    case .Any:
        passing = range
    case .GT:
        passing.start = max(range.start, cond.value + 1)
        passing.length = max(0, range.length - (passing.start - range.start))
    case .LT:
        passing.start = range.start
        passing.length = min(range.length, cond.value - passing.start)
    }
    return
}

merge_ranges :: proc(ranges: ^#soa[dynamic]Range) {
    n := len(ranges)
    if n <= 1 do return

    if !slice.is_sorted(ranges.start[0:len(ranges)]) {
        ranges_slice := ranges[:]
        it := sort.Interface{
            len = proc(it: sort.Interface) -> int {
                s := (^#soa[]Range)(it.collection)
                return len(s)
            },
            less = proc(it: sort.Interface, i, j: int) -> bool {
                s := (^#soa[]Range)(it.collection)
                return s[i].start < s[j].start
            },
            swap = proc(it: sort.Interface, i, j: int) {
                s := (^#soa[]Range)(it.collection)
                s[i], s[j] = s[j], s[i]
            },
            collection = &ranges_slice
        }
        sort.sort(it)
    }
    
    write := 1

    for read in 1..<len(ranges) {
        r := ranges[read]
        last := &ranges[write - 1]
        if last.start + last.length < r.start {
            ranges[write] = r
            write += 1
            continue
        }
        last.length = r.length + r.start - last.start
    }
    
    resize(ranges, write)
}
