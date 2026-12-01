package common

import "core:os"
import "core:fmt"
import "core:terminal/ansi"

pick :: proc(options: []string, header: string) -> (selected: string, ok: bool) {
    if len(options) == 0 {
        return "", false
    }
    if len(options) == 1 {
        return options[0], true
    }

    if !enter_raw_mode() {
        return "", false
    }
    hide_cursor()
    defer {
        leave_raw_mode()
        show_cursor()
    }

    selected_idx := 0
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
            return "", false
        }
        if n == 1 && buf[0] == '\r' {
            return options[selected_idx], true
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
    return "", false
}

draw_menu :: proc(options: []string, header: string, selected_idx: int) -> (lines_drawn: int) {
    if len(options) == 0 {
        return
    }

    if header != "" {
        set_color(99)
        fmt.println(header)
        reset_color()
        lines_drawn += 1
    }

    for option, i in options {
        cursor := i == selected_idx ? '>' : ' '
        if i == selected_idx {
            set_color(212)
        }
        fmt.printfln("%c %s", cursor, option)
        if i == selected_idx {
            reset_color()
        }
        lines_drawn += 1
    }

    fmt.println()
    set_color(241)
    fmt.print("↓↑ ")
    set_color(239)
    fmt.print("navigate • ")
    set_color(241)
    fmt.print("enter ")
    set_color(239)
    fmt.print("submit • ")
    set_color(241)
    fmt.print("escape ")
    set_color(239)
    fmt.print("cancel")
    reset_color()
    lines_drawn += 2

    return
}

move_cursor_up :: proc(lines: int) {
    fmt.printf(ansi.CSI + "%d" + ansi.CPL, lines)
}

clear_line :: proc() {
    fmt.print(ansi.CSI + "2" + ansi.EL)
}

set_color :: proc(color_code: int) {
    fmt.printf(ansi.CSI + ansi.FG_COLOR_8_BIT + ";%d" + ansi.SGR, color_code)
}

reset_color :: proc() {
    fmt.print(ansi.CSI + ansi.RESET + ansi.SGR)
}

hide_cursor :: proc() {
    fmt.print(ansi.CSI + ansi.DECTCEM_HIDE)
}

show_cursor :: proc() {
    fmt.print(ansi.CSI + ansi.DECTCEM_SHOW)
}
