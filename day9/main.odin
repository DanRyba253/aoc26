package day9

import "core:fmt"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) {
    grid := build_grid(input)
    deduce(grid)
    fmt.println(total_print_time(grid))
}

part2 :: proc(input: string) {
    grid := build_grid(input)
    deduce_2(grid)
    fmt.println(total_print_time(grid))
}

Dir :: enum {
    Up, Down, Left, Right,
}

Conn_Status :: enum {
    Available, Connected, Disconnected,
}

Grid :: struct {
    arr: []u8,
    width: int,
    height: int,
}

cell_at :: proc(grid: Grid, pos: [2]int) -> (cell_ptr: ^u8, ok: bool) {
    if pos.x < 0 || pos.x >= grid.width || pos.y < 0 || pos.y >= grid.height do return
    return &(grid.arr[pos.x + pos.y * grid.width]), true
}

opposite_dir :: proc(dir: Dir) -> (opp: Dir) {
    switch dir {
    case .Right:
        opp = .Left
    case .Left:
        opp = .Right
    case .Down:
        opp = .Up
    case .Up:
        opp = .Down
    }
    return
}

get_conn_status :: proc(grid: Grid, pos: [2]int, dir: Dir) -> Conn_Status {
    cell_ptr, cell_ok := cell_at(grid, pos)
    if !cell_ok do return .Disconnected

    cell := cell_ptr^
    if cell == '.' do return .Available

    connected: bool
    switch dir {
    case .Down:
        connected = cell == 'F' || cell == '7' || cell == '|'
    case .Up:
        connected = cell == 'L' || cell == 'J' || cell == '|'
    case .Left:
        connected = cell == '7' || cell == 'J' || cell == '-'
    case .Right:
        connected = cell == 'F' || cell == 'L' || cell == '-'
    }
    if connected {
        return .Connected
    }
    return .Disconnected
}

get_trace_from_dirs :: proc(dir1, dir2: Dir) -> u8 {
    a := int(dir1)
    b := int(dir2)
    if b < a {
        a, b = b, a
    }
    idx := a * 4 + b

    @(static, rodata)
    traces := ".|JL..7F...-"

    return traces[idx]
}

@rodata
adjacents := [Dir][2]int{
    .Up    = { 0, -1},
    .Down  = { 0,  1},
    .Left  = {-1,  0},
    .Right = { 1,  0},
}

analyze_dirs :: proc(grid: Grid, pos: [2]int) -> (connected_dirs, available_dirs: [dynamic; 4]Dir) {
    for adj, dir in adjacents {
        status := get_conn_status(grid, pos + adj, opposite_dir(dir))
        #partial switch status {
        case .Available:
            append(&available_dirs, dir)
        case .Connected:
            append(&connected_dirs, dir)
        }
    }
    return
}

deduce_trace :: proc(grid: Grid, pos: [2]int) -> bool {
    cell, cell_ok := cell_at(grid, pos)
    if !cell_ok || cell^ != '.' do return false

    connected_dirs, available_dirs := analyze_dirs(grid, pos)

    switch {
    case len(connected_dirs) == 2:
        cell^ = get_trace_from_dirs(connected_dirs[0], connected_dirs[1])
        return true
    case len(connected_dirs) == 1 && len(available_dirs) == 1:
        cell^ = get_trace_from_dirs(connected_dirs[0], available_dirs[0])
        return true
    case len(connected_dirs) == 0 && len(available_dirs) == 2:
        cell^ = get_trace_from_dirs(available_dirs[0], available_dirs[1])
        return true
    }
    
    return false
}

deduce_trace_2 :: proc(grid: Grid, pos: [2]int) -> bool {
    cell, cell_ok := cell_at(grid, pos)
    if !cell_ok || cell^ != '.' do return false

    traces_to_fix: int
    for x in 0..<grid.width {
        for y in 0..<grid.height {
            cell := grid.arr[x + y * grid.width]
            if cell != '#' {
                traces_to_fix += 1
            }
        }
    }

    connected_dirs, available_dirs := analyze_dirs(grid, pos)

    switch {
    case len(connected_dirs) == 2:
        cell^ = get_trace_from_dirs(connected_dirs[0], connected_dirs[1])
        return true
    case len(connected_dirs) == 1 && len(available_dirs) == 1:
        cell^ = get_trace_from_dirs(connected_dirs[0], available_dirs[0])
        return true
    case len(connected_dirs) == 0 && len(available_dirs) == 2:
        cell^ = get_trace_from_dirs(available_dirs[0], available_dirs[1])
        return true
    case len(connected_dirs) == 1:
        good_dirs: [dynamic; 4]Dir
        for dir in available_dirs {
            cell^ = get_trace_from_dirs(connected_dirs[0], dir)
            adj_pos := pos + adjacents[dir]
            adj_cell, _ := cell_at(grid, adj_pos)
            deduce_trace(grid, adj_pos)
            loop_length, loop_ok := analyze_loop(grid, pos, dir)
            if !loop_ok || loop_length == traces_to_fix {
                append(&good_dirs, dir) 
            }
            adj_cell^ = '.'
        }
        if len(good_dirs) == 1 {
            cell^ = get_trace_from_dirs(connected_dirs[0], good_dirs[0])
            return true
        }
        cell^ = '.'
    }
    return false
}

analyze_loop :: proc(grid: Grid, pos: [2]int, dir: Dir) -> (loop_length: int, ok: bool) {
    next_pos := pos
    dir := dir

    for {
        next_pos += adjacents[dir]
        loop_length += 1
        if next_pos == pos {
            ok = true
            return
        }

        next_cell_ptr, cell_ok := cell_at(grid, next_pos)
        if !cell_ok || next_cell_ptr^ == '#' || next_cell_ptr^ == '.' do return
        next_cell := next_cell_ptr^

        back_dir := opposite_dir(dir)
        
        dirs := dirs_of_trace[next_cell]
        if dirs[0] == back_dir {
            dir = dirs[1]
        } else if dirs[1] == back_dir {
            dir = dirs[0]
        } else {
            return
        }
    }

    ok = true
    return
}

get_print_time :: proc(grid: Grid, pos: [2]int) -> int {
    cell_ptr, cell_ok := cell_at(grid, pos)
    if !cell_ok || cell_ptr^ == '.' || cell_ptr^ == '#' do return 0
    cell := cell_ptr^

    @(static, rodata)
    base_print_times := [256]int {
        '|' = 2,
        '-' = 3,
        'F' = 5,
        '7' = 7,
        'L' = 11,
        'J' = 13,
    }

    base_print_time := base_print_times[cell]
    pos_factor := 1 + pos.y + 1000 * pos.x
    return base_print_time * pos_factor
}

build_grid :: proc(input: string) -> (grid: Grid) {
    width := strings.index_byte(input, '\n')
    height := len(input) / (width + 1)
    grid_arr := make([dynamic]u8)
    input := input
    for line in strings.split_lines_iterator(&input) {
        append(&grid_arr, line)
    }
    grid = Grid{
        arr = grid_arr[:],
        width = width,
        height = height,
    }
    return
}

deduce :: proc(grid: Grid) {
    done := false
    for !done {
        done = true
        for x in 0..<grid.width {
            for y in 0..<grid.height {
                deduced := deduce_trace(grid, {x, y})
                if deduced {
                    done = false
                }
            }
        }
    }
}

deduce_2 :: proc(grid: Grid) {
    done := false
    for !done {
        done = true
        for x in 0..<grid.width {
            for y in 0..<grid.height {
                deduced := deduce_trace_2(grid, {x, y})
                if deduced {
                    done = false
                }
            }
        }
    }
}

total_print_time :: proc(grid: Grid) -> (res: int) {
    for x in 0..<grid.width {
        for y in 0..<grid.height {
            res += get_print_time(grid, {x, y})
        }
    }
    return
}

@rodata
dirs_of_trace := [256][2]Dir {
    '|' = {.Up, .Down},
    '-' = {.Left, .Right},
    'L' = {.Up, .Right},
    'J' = {.Up, .Left},
    'F' = {.Down, .Right},
    '7' = {.Down, .Left},
}
