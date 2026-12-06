package common

import "core:os"
import "core:fmt"
import "core:terminal/ansi"

pick :: proc(options: []string, header: string) -> (selected_idx: int, ok: bool) {
    if len(options) == 0 {
        return selected_idx, false
    }
    if len(options) == 1 {
        return selected_idx, true
    }

    if !enter_raw_mode() {
        return selected_idx, false
    }
    hide_cursor()
    defer {
        leave_raw_mode()
        show_cursor()
    }

    lines_drawn := draw_menu(options, header, selected_idx)
    defer {
        for _ in 0..<lines_drawn - 1 {
            clear_line()
            move_cursor_up(1)
        }
        clear_line()
    }

    buf: [3]u8
    handle_input: for {
        n, err := os.read(os.stdin, buf[:])
        if err != nil || n == 0 || n == 1 && buf[0] == '\e' {
            return selected_idx, false
        }
        if n == 1 && buf[0] == '\r' {
            return selected_idx, true
        }
        if n == 3 && buf[0] == '\e' && buf[1] == '[' {
            switch buf[2] {
            case 'A':
                selected_idx = (selected_idx - 1) %% len(options)
            case 'B':
                selected_idx = (selected_idx + 1) %% len(options)
            case:
                continue handle_input
            }
            move_cursor_up(lines_drawn - 1)
            lines_drawn = draw_menu(options, header, selected_idx)
        }
    }
    return selected_idx, false
}

draw_menu :: proc(options: []string, header: string, selected_idx: int) -> (lines_drawn: int) {
    if len(options) == 0 {
        return
    }

    if header != "" {
        set_color(99)
        fmt.eprintln(header)
        reset_color()
        lines_drawn += 1
    }

    for option, i in options {
        cursor := i == selected_idx ? '>' : ' '
        if i == selected_idx {
            set_color(212)
        }
        fmt.eprintfln("%c %s", cursor, option)
        if i == selected_idx {
            reset_color()
        }
        lines_drawn += 1
    }

    fmt.eprintln()
    set_color(241)
    fmt.eprint("↓↑ ")
    set_color(239)
    fmt.eprint("navigate • ")
    set_color(241)
    fmt.eprint("enter ")
    set_color(239)
    fmt.eprint("submit • ")
    set_color(241)
    fmt.eprint("escape ")
    set_color(239)
    fmt.eprint("cancel")
    reset_color()
    lines_drawn += 2

    return
}

move_cursor_up :: proc(lines: int) {
    fmt.eprintf(ansi.CSI + "%d" + ansi.CPL, lines)
}

clear_line :: proc() {
    fmt.eprint(ansi.CSI + "2" + ansi.EL)
}

set_color :: proc(color_code: int) {
    fmt.eprintf(ansi.CSI + ansi.FG_COLOR_8_BIT + ";%d" + ansi.SGR, color_code)
}

reset_color :: proc() {
    fmt.eprint(ansi.CSI + ansi.RESET + ansi.SGR)
}

hide_cursor :: proc() {
    fmt.eprint(ansi.CSI + ansi.DECTCEM_HIDE)
}

show_cursor :: proc() {
    fmt.eprint(ansi.CSI + ansi.DECTCEM_SHOW)
}
