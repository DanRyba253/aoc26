package day5

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

Cell :: struct {
    id: int,
    neighbour_ids: [dynamic; 4]int
}

Connections :: struct {
    cells: [dynamic]Cell,
    cell_idx: map[int]int,
}

insert_connection :: proc(connections: ^Connections, a: int, b: int) {
    a_idx, a_ok := connections.cell_idx[a]
    if !a_ok {
        a_idx = len(connections.cells)
        connections.cell_idx[a] = a_idx
        append(&connections.cells, {
            id = a
        })
    }
    append(&connections.cells[a_idx].neighbour_ids, b)
}

cell :: proc(connections: Connections, id: int) -> Cell {
    return connections.cells[connections.cell_idx[id]]
}


part1 :: proc(input: string) -> i128 {
    connections := Connections{
        cells = make([dynamic]Cell),
        cell_idx = make(map[int]int),
    }

    input := input
    for line in strings.split_lines_iterator(&input) {
        dash_idx := strings.index_byte(line, '-')
        start, _ := strconv.parse_int(line[:dash_idx], 10)
        ends := line[dash_idx + 1:]
        for end_str in strings.split_by_byte_iterator(&ends, ',') {
            end, _ := strconv.parse_int(end_str, 10)
            insert_connection(&connections, start, end)
            insert_connection(&connections, end, start)
        }
    }

    // find a corner
    corner: Cell
    for cell in connections.cells {
        if len(cell.neighbour_ids) == 2 {
            corner = cell
            break
        }
    }
    assert(corner.id != 0)

    //reconstruct an edge to another corner
    edge := make([dynamic]Cell)
    last := corner
    current := cell(connections, corner.neighbour_ids[0])
    append(&edge, last)
    append(&edge, current)
    for len(current.neighbour_ids) != 2 {
        next: Cell
        for id in current.neighbour_ids {
            if id == last.id {
                continue
            }
            neighbour := cell(connections, id)
            if len(neighbour.neighbour_ids) == 4 {
                continue
            }
            next = neighbour
            break
        }
        assert(next.id != 0)
        append(&edge, next)
        last = current
        current = next
    }

    // go the middle cell in the edge
    assert(len(edge) % 2 == 1)
    middle := edge[len(edge) / 2] 

    // go towards the middle of the grid from the current cell
    last = middle
    left_id := edge[len(edge) / 2 - 1].id
    right_id := edge[len(edge) / 2 + 1].id
    for id in middle.neighbour_ids {
        if id == left_id || id == right_id {
            continue
        }
        current = cell(connections, id) 
    }

    for _ in 0..<len(edge) / 2 - 1 {
        next_left_id: int
        next_right_id: int
        next: Cell
        for id in current.neighbour_ids {
            if id == last.id {
                continue
            }
            neighbour := cell(connections, id) 
            if slice.any_of(neighbour.neighbour_ids[:], left_id) {
                next_left_id = id
                continue
            }
            if slice.any_of(neighbour.neighbour_ids[:], right_id) {
                next_right_id = id
                continue
            }
            next = neighbour
        }
        last = current
        current = next
        left_id = next_left_id
        right_id = next_right_id
    }

    return i128(current.id)
}

find_coords_by_id :: proc(grid: [dynamic][dynamic]Cell, id: int) -> (coords: [2]int) {
    for y in 0..<len(grid) {
        for x in 0..<len(grid[y]) {
            if grid[y][x].id == id {
                coords = {x, y}
                return
            }
        }
    }
    return
}

part2 :: proc(input: string) -> i128 {
    connections := Connections{
        cells = make([dynamic]Cell),
        cell_idx = make(map[int]int),
    }

    input := input
    for line in strings.split_lines_iterator(&input) {
        dash_idx := strings.index_byte(line, '-')
        start, _ := strconv.parse_int(line[:dash_idx], 10)
        ends := line[dash_idx + 1:]
        for end_str in strings.split_by_byte_iterator(&ends, ',') {
            end, _ := strconv.parse_int(end_str, 10)
            insert_connection(&connections, start, end)
            insert_connection(&connections, end, start)
        }
    }

    // find a corner
    corner: Cell
    for cell in connections.cells {
        if len(cell.neighbour_ids) == 2 {
            corner = cell
            break
        }
    }
    assert(corner.id != 0)

    //reconstruct an edge to another corner
    edge := make([dynamic]Cell)
    last := corner
    current := cell(connections, corner.neighbour_ids[0])
    append(&edge, last)
    append(&edge, current)
    for len(current.neighbour_ids) != 2 {
        next: Cell
        for id in current.neighbour_ids {
            if id == last.id {
                continue
            }
            neighbour := cell(connections, id)
            if len(neighbour.neighbour_ids) == 4 {
                continue
            }
            next = neighbour
            break
        }
        assert(next.id != 0)
        append(&edge, next)
        last = current
        current = next
    }

    // reconstruct the rest of the grid
    grid := make([dynamic][dynamic]Cell)
    append(&grid, edge)

    for _ in 0..<len(edge) - 1 {
        next_edge := make([dynamic]Cell)
        last_edge := grid[len(grid) - 1]
        for id in last_edge[0].neighbour_ids {
            if id == last_edge[1].id || len(grid) > 1 && id == grid[len(grid) - 2][0].id {
                continue
            }
            current = cell(connections, id)
        }
        last = current
        append(&next_edge, current)
        i := 0
        for _ in 0..<len(edge) - 1 {
            next: Cell
            for id in current.neighbour_ids {
                if id == last.id || id == last_edge[i].id {
                    continue
                }
                neighbour := cell(connections, id)
                if slice.any_of(neighbour.neighbour_ids[:], last_edge[i + 1].id) {
                    next = cell(connections, id)
                    break
                }
            }
            append(&next_edge, next)
            last = current
            current = next
            i += 1
        }
        append(&grid, next_edge)
    }

    //figure out how to flip, rotate and translate the grid to align the coordinates

    target_1 := [2]int{47, 30}
    target_2 := [2]int{29, 59}
    target_3 := [2]int{56, 35}

    grid_1 := find_coords_by_id(grid, 1)
    grid_2 := find_coords_by_id(grid, 2)
    grid_3 := find_coords_by_id(grid, 3)
    grid_2026 := find_coords_by_id(grid, 2026)

    translation := target_1 - grid_1
    diff_2 := grid_2 - grid_1
    diff_3 := grid_3 - grid_1
    diff_2026 := grid_2026 - grid_1

    flips := [2]matrix[2, 2]int {
        {1, 0, 0, 1}, {1, 0, 0, -1}
    }
    rotations := [4]matrix[2, 2]int{
        {1, 0, 0, 1}, {0, -1, 1, 0}, {-1, 0, 0, -1}, {0, 1, -1, 0}
    }

    search: for flip in flips {
        for rotation in rotations {
            new_2 := diff_2 * flip * rotation + grid_1 + translation
            if new_2 != target_2 {
                continue
            }
            new_3 := diff_3 * flip * rotation + grid_1 + translation
            if new_3 != target_3 {
                continue
            }
            new_2026 := diff_2026 * flip * rotation + grid_1 + translation
            fmt.printfln("%d,%d", new_2026.x, new_2026.y)
            break search
        }
    }
    return -1
}
