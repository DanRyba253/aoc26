package day5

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
