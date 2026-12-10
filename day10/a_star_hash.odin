package day10

import pq "core:container/priority_queue"

Queue_Entry :: struct($Node_T: typeid) {
    f: int,
    g: int,
    node: Node_T,
}

less :: proc(a, b: Queue_Entry($Node_T)) -> bool {
    return a.f < b.f
}

a_star_hash :: proc(
    ctx: $Ctx_T,
    start: $Node_T,
    $is_goal: proc(Ctx_T, Node_T) -> bool,
    $neighbours: proc(Ctx_T, Node_T) -> $Iterator_T,
    $iterate_neighbours: proc(Ctx_T, ^Iterator_T) -> (Node_T, int, bool),
    $h: proc(Ctx_T, Node_T) -> int,
    $key: proc(Ctx_T, Node_T) -> int,
) -> int {
    best_g := make(map[int]int)
    best_g[key(ctx, start)] = 0 

    closed := make(map[int]struct{})

    open: pq.Priority_Queue(Queue_Entry(Node_T))

    pq.init(&open, less, pq.default_swap_proc(Queue_Entry(Node_T)))
    pq.push(&open, { h(ctx, start), 0, start })

    defer {
        delete(best_g)
        delete(closed)
        pq.destroy(&open)
    }

    for pq.len(open) > 0 {
        entry := pq.pop(&open)
        k := key(ctx, entry.node)

        if k in closed {
            continue
        }

        if entry.g > (best_g[k] or_else max(int)) {
            continue
        }

        closed[k] = {}

        if is_goal(ctx, entry.node) {
            return entry.g
        }

        it := neighbours(ctx, entry.node)
        for nbr, edge_cost in iterate_neighbours(ctx, &it) {
            kn := key(ctx, nbr)
            if kn in closed {
                continue
            }
            tentative_g := entry.g + edge_cost
            if tentative_g < (best_g[kn] or_else max(int)) {
                best_g[kn] = tentative_g
                f_nbr := tentative_g + h(ctx, nbr)
                pq.push(&open, { f_nbr, tentative_g, nbr })
            }
        }
    }
    return max(int)
}


