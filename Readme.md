# ARM32 Assembly Shell - Group 73

## Project Overview

This project implements a fully functional command-line shell written entirely in ARM32 assembly language. The shell provides an interactive environment where users can execute various commands, perform arithmetic operations, and manage terminal output - all implemented at the instruction level without using high-level libraries.

## Features

### Supported Commands

| Command | Description |
|---------|-------------|
| `hello` | Prints "Hello World!" |
| `help` | Displays the list of supported commands with usage |
| `clear` | Clears the terminal screen using ANSI escape codes |
| `exit` | Terminates the shell process via system call |
| `hex <num>` | Converts a decimal number to hexadecimal |
| `avg <n1> ... <n7>` | Computes the average of up to 7 integers, showing 3 decimal places |
| `add <n1> ... <n7>` | Sums up to 7 integers and prints the result |
| `echo <msg>` | Reprints the input message |

### Technical Highlights

- **Pure ARM32 Assembly**: All functionality implemented directly in assembly
- **Linux Syscall Interface**: Direct kernel communication using software interrupts
- **Fixed-Point Arithmetic**: Implements decimal calculations without floating-point units
- **ANSI Escape Sequences**: Terminal control and formatting
- **Robust Error Handling**: Comprehensive input validation and error messages
- **Memory Efficiency**: Optimized memory usage with proper section management

## Project Structure

### Memory Sections

- **`.data`**: Initialized data (prompt messages, command strings, error messages)
- **`.bss`**: Uninitialized memory (input buffers, argument arrays)
- **`.text`**: Executable code (main program logic, utility functions)

### Key Components

1. **Main Shell Loop**: Continuous prompt-read-parse-execute cycle
2. **Command Dispatcher**: String comparison and handler invocation
3. **Input Parser**: Tokenization of user input into arguments
4. **Utility Functions**: String operations, number conversions, I/O routines
5. **Command Handlers**: Individual implementations for each supported command

## Core Utilities

### I/O Functions
- `print_string`: Outputs null-terminated strings
- `print_char`: Outputs single characters
- `read_input`: Reads user input from stdin

### String Utilities
- `string_length`: Calculates string length
- `strcmp`: Compares two strings
- `trim_newline`: Removes trailing newlines
- `parse_input`: Tokenizes input into arguments

### Number Utilities
- `parse_int`: Converts string to integer
- `int_to_str`: Converts integer to decimal string
- `int_to_hex`: Converts integer to hexadecimal string
- `divmod`: Performs integer division with remainder

## System Calls Used

The shell interfaces with Linux using these syscalls:
- **Syscall #3 (read)**: Read input from stdin
- **Syscall #4 (write)**: Write output to stdout
- **Syscall #1 (exit)**: Terminate process

## Advanced Features

### Fixed-Point Arithmetic
The `avg` command implements decimal precision using fixed-point arithmetic:
- Scales numbers by 1000 to preserve 3 decimal places
- Performs integer division and extracts fractional parts
- Formats output with proper decimal point and leading zeros

### Hexadecimal Conversion
The `hex` command demonstrates bitwise manipulation:
- Processes 4-bit nibbles using logical shifts
- Converts values to ASCII hex digits ('0'-'9', 'A'-'F')
- Handles 32-bit unsigned integers

## Building and Running

### Prerequisites
- ARM cross-compilation tools
- QEMU for ARM emulation

### Compilation
```bash
arm-linux-gnueabi-gcc -Wall shell.s -o shell
```

### Execution
```bash
qemu-arm -L /usr/arm-linux-gnueabi shell
```

## Example Usage

```bash
shell> hello
Hello World!

shell> add 5 10 15
Sum: 30

shell> avg 10 20 30
Avg: 20.000

shell> hex 255
Hex: 0x000000FF

shell> echo Hello Assembly World!
Hello Assembly World!

shell> clear
# Terminal clears

shell> help
# Displays command list

shell> exit
Exiting shell...
```

## Security Features

- **Non-executable Stack**: Uses `.note.GNU-stack` directive to prevent executable stack warnings
- **Input Validation**: Checks for buffer overflows and invalid arguments
- **Safe String Handling**: Proper null-termination and bounds checking

## Error Handling

The shell provides comprehensive error messages for:
- Unknown commands
- Too many arguments (maximum 7 for arithmetic commands)
- Input that exceeds buffer size (127 characters)
- Invalid numeric input

## Code Architecture

The project demonstrates clean assembly programming practices:
- Modular function design with proper register preservation
- Clear separation between data, code, and uninitialized sections
- Systematic use of software interrupts for system calls
- Efficient algorithms for string and number manipulation

## Educational Value

This project serves as an excellent example of:
- Low-level system programming in ARM assembly
- Linux system call interface usage
- Command-line interface implementation
- Arithmetic operations without floating-point support
- Memory management and optimization in assembly

## Team

**Group 73**
- E/23/442 - D.K.G.P.C.B. Wijerathne
- E/23/403 - D.J. Thotagamuwa

**Course**: CO1020 Computer Systems Programming  
**Department**: Computer Engineering, University of Peradeniya  
**Date**: July 27, 2025

---

This project represents a comprehensive implementation of shell functionality at the assembly level, demonstrating deep understanding of computer architecture, system calls, and low-level programming concepts.