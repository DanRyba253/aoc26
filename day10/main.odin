package day10

import "core:hash"
import "core:slice"
import "core:strings"
import "core:fmt"
import "../common"

main :: proc() {
    common.run(part1, part2, #directory)
}

part1 :: proc(input: string) {
    groups := parse_input(input)
    len_prod := 1
    for group in groups {
        len_sum := 0
        for maze in group {
            len_sum += shortest_path_len(maze)
        }
        len_prod *= len_sum
    }
    fmt.println(len_prod)
}

part2 :: proc(input: string) {
    groups := parse_input(input)
    len_prod := 1
    for group in groups {
        for maze in group {
            calculate_distances(maze)
        }
        len_prod *= a_star_hash(
            group,
            start_node(group),
            is_goal,
            neighbours,
            iterate_neighbours,
            h,
            key
        )
    }
    fmt.println(len_prod)
}

Cell_Type :: enum { Path, Wall }

Cell :: struct {
    type: Cell_Type,
    discovered: bool,
    dist: int,
}

Maze :: struct {
    grid: []Cell,
    width, height: int,
    robot_pos: [2]int,
    shelter_pos: [2]int
}

parse_input :: proc(input: string) -> [][]Maze {
    input := input
    groups := make([dynamic][]Maze)
    group_lines_arr := make([dynamic]string)
    defer delete(group_lines_arr)

    for {
        line, line_ok := strings.split_lines_iterator(&input)
        if line != "" {
            append(&group_lines_arr, line[1:len(line) - 1])
            continue
        }

        defer clear(&group_lines_arr)
        group_lines := group_lines_arr[1:len(group_lines_arr) - 1]

        boundary_idxs := make([dynamic]bool)
        defer delete(boundary_idxs)
        
        for c in group_lines[0] {
            append(&boundary_idxs, c == '#')
        }

        for line in group_lines[1:] {
            for c, i in line {
                boundary_idxs[i] &= c == '#' 
            }
        }

        group := make([dynamic]Maze)
        
        last_boundary := -1
        for {
            next_boundary, found := slice.linear_search(boundary_idxs[last_boundary + 1:], true)
            next_boundary += last_boundary + 1
            if !found {
                next_boundary = len(boundary_idxs)
            }
            
            maze: Maze
            maze_grid := make([dynamic]Cell)

            for group_line in group_lines {
                line := group_line[last_boundary + 1:next_boundary]
                maze.width = len(line)
                for c, i in line {
                    cell: Cell
                    switch c {
                    case '.', '@', 'S':
                        cell.type = .Path
                    case '#':
                        cell.type = .Wall
                    }
                    append(&maze_grid, cell)
                    if c == '@' {
                        maze.robot_pos = {i, maze.height}
                    }
                    if c == 'S' {
                        maze.shelter_pos = {i, maze.height}
                    }
                }
                maze.height += 1
            }

            maze.grid = maze_grid[:]
            append(&group, maze)

            last_boundary = next_boundary
            if !found {
                break
            }
        }

        append(&groups, group[:])
        
        if !line_ok do break
    }

    return groups[:]
}

cell_at :: proc(maze: Maze, pos: [2]int) -> ^Cell {
    if pos.x < 0 || pos.x >= maze.width || pos.y < 0 || pos.y >= maze.height {
        return nil
    }
    return &(maze.grid[pos.x + pos.y * maze.width])
}

@rodata
directions := [4][2]int {
    {0, -1}, {1, 0}, {0, 1}, {-1, 0}
}

calculate_distances :: proc(maze: Maze) {
    buf_1 := make([dynamic][2]int)
    buf_2 := make([dynamic][2]int)
    defer {
        delete(buf_1)
        delete(buf_2)
    }
    
    to_visit := &buf_1
    newly_discovered := &buf_2
    
    shelter_cell := cell_at(maze, maze.shelter_pos)
    shelter_cell.discovered = true
    shelter_cell.dist = 0
    append(to_visit, maze.shelter_pos)

    for len(to_visit) > 0 {
        clear(newly_discovered)
        for pos in to_visit {
            cell := cell_at(maze, pos)
            for dir in directions {
                adj_cell := cell_at(maze, pos + dir)
                if adj_cell == nil || adj_cell.type == .Wall do continue
                if !adj_cell.discovered {
                    adj_cell.discovered = true
                    adj_cell.dist = cell.dist + 1
                    append(newly_discovered, pos + dir)
                }
            }
        }
        to_visit, newly_discovered = newly_discovered, to_visit
    }
}

shortest_path_len :: proc(maze: Maze) -> int {
    calculate_distances(maze)
    return cell_at(maze, maze.robot_pos).dist
}

Node :: [12][2]int

start_node :: proc(group: []Maze) -> (res: Node) {
    for maze, i in group {
        res[i] = maze.robot_pos
    }
    return
}

is_goal :: proc(group: []Maze, node: Node) -> bool {
    for maze, i in group {
        if maze.shelter_pos != node[i] {
            return false
        }
    }
    return true
}

Iterator :: struct {
    node: Node,
    next_dir: int,
}

neighbours :: proc(group: []Maze, node: Node) -> (it: Iterator) {
    it.node = node
    return
}

iterate_neighbours :: proc(group: []Maze, it: ^Iterator) -> (next: Node, edge_cost: int, ok: bool) {
    next = it.node
    edge_cost = 1
    for {
        if it.next_dir >= 4 {
            return
        }
        dir := directions[it.next_dir]
        it.next_dir += 1
    
        same_node := true
        for maze, i in group {
            next_pos := next[i] + dir
            next_cell := cell_at(maze, next_pos)
            if next_cell != nil && next_cell.type == .Path {
                next[i] = next_pos
                same_node = false
            }
        }

        if same_node {
            continue
        }

        ok = true
        return
    }
}

h :: proc(group: []Maze, node: Node) -> int {
    max_dist := 0
    for maze, i in group {
        cell := cell_at(maze, node[i])
        if cell != nil {
            max_dist = max(max_dist, cell.dist)
        }
    }
    return max_dist
}

key :: proc(group: []Maze, node: Node) -> int {
    node := node
    data := slice.reinterpret([]byte, node[:len(group)])
    return int(hash.fnv64a(data))
}
