package day12

import "core:strings"
import "core:fmt"
import "../common"

SIZE :: 19
AREA :: SIZE * SIZE

main :: proc() {
    common.run(part1, nil, #directory)
}

part1 :: proc(input: string) {
    buf1: [256][Dir_Pair]int
    buf2: [256][Dir_Pair]int

    lengths := &buf1
    new_lengths := &buf2

    lengths['.'] = [Dir_Pair]int{.Up_Down..=.Right_Left = 1}
    lengths['#'] = [Dir_Pair]int{.Up_Down..=.Right_Left = max(int)}

    rooms := parse_rooms(input)
    
    for room in rooms {
        new_lengths[room.name] = get_lengths(room.mundane, lengths^, 1)    
    }
    lengths, new_lengths = new_lengths, lengths

    h_factor := SIZE

    for _ in 0..<8 {
        for room in rooms {
            new_lengths[room.name] = get_lengths(room.recursive, lengths^, h_factor)    
        }
        lengths, new_lengths = new_lengths, lengths
        h_factor *= SIZE
    }
    
    for room in rooms {
        if room.name != 'T' do continue
        t_lengths := get_lengths(room.recursive, lengths^, h_factor)
        fmt.println(t_lengths[.Right_Left] - 1)
    }
}

Room :: struct {
    name: u8,
    mundane: [AREA]u8,
    recursive: [AREA]u8
}

get_line :: proc(text: ^string) -> (line: string) {
    line, _ = strings.split_lines_iterator(text)
    return
}

skip :: proc(text: ^string, skip: int) {
    for _ in 0..<skip {
        _, _ = strings.split_lines_iterator(text)
    }
}

parse_rooms :: proc(input: string) -> [dynamic]Room {
    rooms := make([dynamic]Room)
    input := input
    for len(input) > 0 {
        room: Room
        name_line := get_line(&input)
        skip(&input, 1)
        room.name = name_line[6]
        for i in 0..<SIZE {
            line := get_line(&input)
            row_start := i * SIZE
            row_end := row_start + SIZE
            dst := room.recursive[row_start:row_end]
            src := transmute([]u8)line
            copy(dst, src)
        }
        skip(&input, 1)
        for i in 0..<SIZE {
            line := get_line(&input)
            row_start := i * SIZE
            row_end := row_start + SIZE
            dst := room.mundane[row_start:row_end]
            src := transmute([]u8)line
            copy(dst, src)
        }
        skip(&input, 2)
        append(&rooms, room)
    }
    return rooms
}

Dir :: enum {
    Up, Down, Right, Left
}

Dir_Pair :: enum {
    Up_Down,
    Up_Right,
    Up_Left,
    Down_Right,
    Down_Left,
    Right_Left
}

@rodata
dir_vectors := [Dir][2]int{
    .Up    = { 0, -1},
    .Down  = { 0,  1},
    .Right = { 1,  0},
    .Left  = {-1,  0}
}

in_bounds :: proc(pos: [2]int) -> bool {
    return pos.x >= 0 && pos.x < SIZE && pos.y >= 0 && pos.y < SIZE
}

get_dir_pair :: proc(dir1: Dir, dir2: Dir) -> Dir_Pair {
    dir1, dir2 := dir1, dir2
    if dir1 > dir2 {
        dir1, dir2 = dir2, dir1
    }
    a: int
    #partial switch dir1 {
    case .Up:
        a = -1
    case .Down:
        a = 1
    case .Right:
        a = 2
    }
    return Dir_Pair(a + int(dir2))
}

opposite_dir :: proc(dir: Dir) -> (opp: Dir) {
    switch dir {
    case .Up:
        opp = .Down
    case .Down:
        opp = .Up
    case .Right:
        opp = .Left
    case .Left:
        opp = .Right
    }
    return
}

get_lengths :: proc(
    room: [AREA]u8,
    prev_lengths: [256][Dir_Pair]int,
    h_factor: int,
) -> (lengths: [Dir_Pair]int) {
    for dir_pair in Dir_Pair {
        dir1, dir2 := split_dir_pair(dir_pair)

        Ctx :: struct {
            end_pos: [2]int,
            room: [AREA]u8,
            prev_lengths: [256][Dir_Pair]int,
            h_factor: int
        }

        end_pos: [2]int
        switch dir2 {
        case .Up:
            end_pos = {SIZE / 2, -1}
        case .Down:
            end_pos = {SIZE / 2, SIZE}
        case .Left:
            end_pos = {-1, SIZE / 2}
        case .Right:
            end_pos = {SIZE, SIZE / 2}
        }

        ctx := Ctx{
            end_pos = end_pos,
            room = room,
            prev_lengths = prev_lengths,
            h_factor = h_factor
        }

        Node :: struct {
            pos: [2]int,
            edge: Dir,
        }

        start_pos: [2]int
        switch dir1 {
        case .Up:
            start_pos = {SIZE / 2, 0}
        case .Down:
            start_pos = {SIZE / 2, SIZE - 1}
        case .Left:
            start_pos = {0, SIZE / 2}
        case .Right:
            start_pos = {SIZE - 1, SIZE / 2}
        }

        start := Node{
            pos = start_pos,
            edge = dir1
        }

        is_goal :: proc(ctx: Ctx, node: Node) -> bool {
            return ctx.end_pos == node.pos
        }

        Iterator :: struct {
            node: Node,
            dir_idx: int,
        }

        neighbours :: proc(ctx: Ctx, node: Node) -> Iterator {
            return {
                node = node,
                dir_idx = 0
            }
        }

        iterate_neigbours :: proc(ctx: Ctx, it: ^Iterator) -> (new_node: Node, cost: int, ok: bool) {
            for {
                if it.dir_idx >= 4 do return
                dir := Dir(it.dir_idx)
                it.dir_idx += 1
                if dir == it.node.edge do continue
                new_pos := it.node.pos + dir_vectors[dir]
                if !in_bounds(new_pos) && new_pos != ctx.end_pos do continue
                dir_pair := get_dir_pair(it.node.edge, dir)
                c := ctx.room[it.node.pos.x + it.node.pos.y * SIZE]
                cost = ctx.prev_lengths[c][dir_pair]
                if cost == max(int) do continue
                new_node.pos = new_pos
                new_node.edge = opposite_dir(dir)
                ok = true
                return
            }
        }

        h :: proc(ctx: Ctx, node: Node) -> int {
            vec := ctx.end_pos - node.pos
            return (abs(vec.x) + abs(vec.y)) * ctx.h_factor
        }

        key :: proc(ctx: Ctx, node: Node) -> int {
            pos_key := node.pos.x + node.pos.y * SIZE
            return pos_key * 4 + int(node.edge)
        }

        lengths[dir_pair] = a_star_hash(
            ctx,
            start,
            is_goal,
            neighbours,
            iterate_neigbours,
            h,
            key
        )
    }
    return
}

split_dir_pair :: proc(dir_pair: Dir_Pair) -> (dir1: Dir, dir2: Dir) {
    switch dir_pair {
    case .Up_Down:
        dir1 = .Up
        dir2 = .Down
    case .Up_Right:
        dir1 = .Up
        dir2 = .Right
    case .Up_Left:
        dir1 = .Up
        dir2 = .Left
    case .Down_Right:
        dir1 = .Down
        dir2 = .Right
    case .Down_Left:
        dir1 = .Down
        dir2 = .Left
    case .Right_Left:
        dir1 = .Right
        dir2 = .Left
    }
    return
}
