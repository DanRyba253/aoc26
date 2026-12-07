package day7

import "core:fmt"
import "core:strconv"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

Equation :: struct {
    labels: [3]string,
    coeffs: [3]int,
    consts: [2]int,
}

split :: strings.split_by_byte_iterator

pint :: proc(str: string) -> (n: int, ok: bool) {
    return strconv.parse_int(str, 10)
}

consume_word :: proc(str: ^string, word: string) -> bool {
    w := split(str, ' ') or_return
    return w == word
}

consume_int :: proc(str: ^string, del: byte) -> (n: int, ok: bool) {
    n_str := split(str, del) or_return
    return pint(n_str)
}

consume_coords :: proc(str: ^string) -> (x, y: int, ok: bool) {
    x = consume_int(str, ',') or_return
    y = consume_int(str, ' ') or_return
    ok = true
    return
}

parse_equation_absolute :: proc(line: string) -> (eq: Equation, ok: bool) {
    line := line
    eq.labels[0] = split(&line, ' ') or_return
    eq.coeffs[0] = 1
    consume_word(&line, "is") or_return
    consume_word(&line, "at") or_return
    eq.consts.x, eq.consts.y = consume_coords(&line) or_return
    ok = line == ""
    return
}

parse_equation_relative :: proc(line: string) -> (eq: Equation, ok: bool) {
    line := line
    eq.labels[0] = split(&line, ' ') or_return
    eq.coeffs[0] = 1
    consume_word(&line, "is") or_return
    eq.consts.x, eq.consts.y = consume_coords(&line) or_return
    consume_word(&line, "from") or_return
    eq.labels[1] = split(&line, ' ') or_return
    eq.coeffs[1] = -1
    ok = line == ""
    return
}

parse_equation_between :: proc(line: string) -> (eq: Equation, ok: bool) {
    line := line
    eq.labels[0] = split(&line, ' ') or_return
    eq.coeffs[0] = 2
    consume_word(&line, "is") or_return
    consume_word(&line, "between") or_return
    eq.labels[1] = split(&line, ' ') or_return
    eq.coeffs[1] = -1
    consume_word(&line, "and") or_return
    eq.labels[2] = split(&line, ' ') or_return
    eq.coeffs[2] = -1
    ok = line == ""
    return
}

parse_equation :: proc(line: string) -> (eq: Equation, ok: bool) {
    eq, ok = parse_equation_absolute(line)
    if ok do return
    eq, ok = parse_equation_relative(line)
    if ok do return
    eq, ok = parse_equation_between(line)
    return
}


build_matrix :: proc(input: string) -> (mat: [][]f64, label_to_idx: map[string]int) {
    label_to_idx = make(map[string]int)
    idx := 0

    equations := make([dynamic]Equation)
    defer delete(equations)
    
    input := input
    for line in strings.split_lines_iterator(&input) {
        eq, ok := parse_equation(line)
        if !ok {
            fmt.eprintfln("Failed to parse line: %s", line)
            continue
        }
        append(&equations, eq)
    }

    for eq in equations {
        for label in eq.labels {
            if label == "" do break
            _, value, just_inserted, _ := map_entry(&label_to_idx, label)
            if just_inserted {
                value^ = idx
                idx += 2
            }
        }
    }

    label_count := len(label_to_idx)

    mat = make([][]f64, len(equations) * 2)

    for eq, eq_idx in equations {
        row_x := make([]f64, label_count * 2 + 1)
        row_y := make([]f64, label_count * 2 + 1)
        for label, i in eq.labels {
            if label == "" do break
            idx = label_to_idx[label]
            coeff := eq.coeffs[i]
            row_x[idx] = f64(coeff)
            row_y[idx + 1] = f64(coeff)
        }
        row_x[label_count * 2] = f64(eq.consts.x)
        row_y[label_count * 2] = f64(eq.consts.y)
        mat[eq_idx * 2] = row_x
        mat[eq_idx * 2 + 1] = row_y
    }

    return
}

swap :: proc(arr: []$T, i: int, j: int) {
    temp := arr[i]
    arr[i] = arr[j]
    arr[j] = temp
}

reduce :: proc(mat: [][]f64) {
    row_count := len(mat)
    col_count := len(mat[0])

    current_row := 0
    current_col := 0

    for current_row < row_count && current_col < col_count - 1 {
        pivot_row := -1
        find_pivot: for current_col < col_count - 1 {
            max_value := 1e-9
            for i in current_row..<row_count {
                v := abs(mat[i][current_col])
                if v > max_value {
                    pivot_row = i
                    max_value = v
                }
            }
            if pivot_row != -1 do break
            current_col += 1
        }
        if pivot_row == -1 do return

        swap(mat, current_row, pivot_row)

        pivot := mat[current_row][current_col]
        for c in current_col..<col_count {
            mat[current_row][c] /= pivot
        }

        for r in 0..<row_count {
            if r == current_row do continue
            factor := mat[r][current_col]
            if abs(factor) < 1e-9 do continue
            for c in current_col..<col_count {
                mat[r][c] -= factor * mat[current_row][c]
            }
            mat[r][current_col] = 0
        }

        current_row += 1
        current_col += 1
    }
}


find_solution :: proc(mat: [][]f64) -> (solution: []f64) {
    var_count := len(mat[0]) - 1
    solution = make([]f64, var_count)
    #reverse for row in mat {
        pivot := -1
        for x, i in row[:var_count] {
            if x != 0 {
                pivot = i
                break
            }
        }
        if pivot == -1 do continue
        value := row[var_count]
        for i in pivot + 1..<var_count {
            value -= solution[i] * row[i]
        }
        solution[pivot] = value / row[pivot]
    }
    return
}

part1 :: proc(input: string) {
    mat, label_to_idx := build_matrix(input)
    reduce(mat)
    solution := find_solution(mat)
    idx := label_to_idx["SHOVEL"]
    fmt.printfln("%v,%v", solution[idx], solution[idx + 1])
}



part2 :: proc(input: string) {
    mat, label_to_idx := build_matrix(input)
    reduce(mat)
    solution := find_solution(mat)
    idx := label_to_idx["X"]
    fmt.printfln("%v,%v", solution[idx], solution[idx + 1])
}
