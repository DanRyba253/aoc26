package common

import "core:sys/posix"
import "core:sys/windows"

_raw_mode_active: bool

POSIX :: ODIN_OS == .Linux ||
         ODIN_OS == .Darwin ||
         ODIN_OS == .NetBSD ||
         ODIN_OS == .OpenBSD ||
         ODIN_OS == .FreeBSD

WINDOWS :: ODIN_OS == .Windows

when POSIX {
    _orig_termios: posix.termios
}

when WINDOWS {
    _stdin_handle:  windows.HANDLE
    _orig_console_mode: windows.DWORD
}

enter_raw_mode :: proc() -> bool {
    if _raw_mode_active {
        return false
    }

    when POSIX {
        if posix.tcgetattr(posix.STDIN_FILENO, &_orig_termios) != .OK {
            return false
        }

        raw := _orig_termios
        raw.c_lflag &~= {.ICANON, .ECHO, .ISIG}
        raw.c_iflag &~= {.ICRNL}

        if posix.tcsetattr(posix.STDIN_FILENO, .TCSANOW, &raw) != .OK {
            return false
        }

    } else when WINDOWS {
        _stdin_handle = windows.GetStdHandle(windows.STD_INPUT_HANDLE)
        if _stdin_handle == windows.INVALID_HANDLE_VALUE {
            return false
        }

        if !windows.GetConsoleMode(_stdin_handle, &_orig_console_mode) {
            return false
        }

        raw_mode := _orig_console_mode
        raw_mode &~= windows.ENABLE_LINE_INPUT
        raw_mode &~= windows.ENABLE_ECHO_INPUT
        raw_mode &~= windows.ENABLE_PROCESSED_INPUT
        raw_mode |=  windows.ENABLE_VIRTUAL_TERMINAL_INPUT

        if !windows.SetConsoleMode(_stdin_handle, raw_mode) {
            return false
        }

    } else {
        return false
    }

    _raw_mode_active = true
    return true
}

leave_raw_mode :: proc() {
    if !_raw_mode_active {
        return
    }

    when POSIX {
        posix.tcsetattr(posix.STDIN_FILENO, .TCSANOW, &_orig_termios)
    } else when WINDOWS {
        windows.SetConsoleMode(_stdin_handle, _orig_console_mode)
    }

    _raw_mode_active = false
}
