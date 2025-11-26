@ ******************************************************************************** @
@ ******************************************************************************** @
@                          SECTION: .data (Initialized Data)                       @
@ ******************************************************************************** @
@ ******************************************************************************** @
.section .data

@ Prompt message displayed for user input
prompt_msg:     .asciz "shell>  "

@ Standard command responses
msg_hello:      .asciz "Hello World!\n"
msg_help:       .ascii "\n"
                .ascii "    |=============================================================|\n"
                .ascii "    |                    --- Command  List ---                    |\n"
                .ascii "    |=============================================================|\n"
                .ascii "    |   hello             - Prints 'Hello World!'                 |\n"
                .ascii "    |   help              - Displays this help message            |\n"
                .ascii "    |   exit              - Terminates the shell                  |\n"
                .ascii "    |   clear             - Clears the terminal screen            |\n"
                .ascii "    |=============================================================|\n"
                .ascii "    |                   --- Custom Commands ---                   |\n"
                .ascii "    |=============================================================|\n"
                .ascii "    |   echo [msg]        - Prints the message back to the screen |\n"
                .ascii "    |   add [x] [y] ...   - Adds upto 7 numbers                   |\n"
                .ascii "    |   hex [num]         - Convert a decimal into a hexa-decimal |\n"
                .ascii "    |   avg [a] [b] ...   - Prints average of upto 7 numbers      |\n"
                .asciz "    |=============================================================|\n\n"

msg_unknown:    .asciz "Unknown command.\n"
msg_toomany:    .asciz "Error: Too many arguments.\n"
msg_input_long: .asciz "Error: Input too long.\n"
msg_exit:       .asciz "Exiting shell...\n"

@ ANSI escape sequence to clear terminal
clear_seq:      .asciz "\033[H\033[2J"  @ Cursor home and clear screen

@ clear_seq:      .asciz "\x1b[2J\x1b[H"          @ hexadecimal 
@ clear_seq:      .asciz "\033[2J\033[H"          @ octal 
@ \033    | \x1b     is the escape character,
@ \x1b[2J | \033[2J  clears the screen,
@ \x1b[H  | \033[H   moves the cursor to the top-left corner

@ --- Command keywords to be compared with user input ---
cmd_hello:      .asciz "hello"
cmd_help:       .asciz "help"
cmd_clear:      .asciz "clear"
cmd_exit:       .asciz "exit"
cmd_hex:        .asciz "hex"
cmd_avg:        .asciz "avg"
cmd_echo:       .asciz "echo"
cmd_add:        .asciz "add"

@ Response prefixes
hex_prefix:     .asciz "Hex: 0x"
avg_prefix:     .asciz "Avg: "
newline:        .asciz "\n"
sum_prefix:     .asciz "Sum: "



@ ******************************************************************************** @
@ ******************************************************************************** @
@                          SECTION: .bss (Uninitialized Data)                      @
@ ******************************************************************************** @
@ ******************************************************************************** @
.section .bss               @ reserve uninitialized space
.align 4                    @ ensure 4-byte alignment before buffers

input_buffer:   .skip 128   @ Buffer for raw input from user
argv:           .skip 64    @ Array of string pointers (max 16 args)
argc:           .skip 4     @ Number of parsed arguments
hex_buffer:     .skip 16    @ Buffer to hold converted hex string
int_buffer:     .skip 16    @ Buffer to hold converted int-to-str result




@ ******************************************************************************** @
@ ******************************************************************************** @
@                           SECTION: .text (Code Section)                          @
@ ******************************************************************************** @
@ ******************************************************************************** @

.section .text
.global main

@ =================================================================================
@                               FUNCTION: main
@  Description: Main shell loop - prompts, reads input, parses, and dispatches
@ =================================================================================
main:
    PUSH {lr}

@ ---------------------------------------------------------------------------------
shell_loop:
    @ Display prompt
    LDR r0, =prompt_msg
    BL print_string                     @ Print prompt message "shell>  "

    @ Read input into buffer
    LDR r0, =input_buffer               @ Pointer to input buffer
    MOV r1, #128                        @ Max input size
    BL read_input                       @ read input from stdin into buffer

    @ Check if input is too long (max allowed = 127)
    CMP r0, #127         
    BGE input_too_long                  @ If input too long, handle error

    @ Trim newline and tokenize input
    BL trim_newline                     @ Remove trailing newline
    BL parse_input                      @ Tokenize input into argv and set argc 

    @ Check if any arguments parsed
    LDR r1, =argc                       @ Load address of argc (number of args)
    LDR r0, [r1]                        @ Load argc value into r0
    CMP r0, #0                          @ Check if argc is null
    BEQ shell_loop                      @ If no arguments, loop back to prompt
@---------------------------------------------------------------------------------

    @ Match and execute commands
    @ -- check for "hello" command --
    LDR r1, =argv                       @ Load address of argv (1st arg)
    LDR r0, [r1]                        @ Load first argument (command) 
    LDR r1, =cmd_hello                  @ Load address of "hello" command
    BL strcmp                           @ Compare command with "hello"
    CMP r0, #0                          @ If equal, execute do_hello
    BEQ do_hello                        

    @ -- check for "help" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_help                   @ Load address of "help" command
    BL strcmp                           @ Compare command with "help"
    CMP r0, #0                          @ If equal, execute do_help 
    BEQ do_help

    @ -- check for "clear" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_clear                  @ Load address of "clear" command
    BL strcmp                           @ Compare command with "clear"
    CMP r0, #0                          @ If equal, execute do_clear                  
    BEQ do_clear

    @ -- check for "exit" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_exit                   @ Load address of "exit" command    
    BL strcmp                           @ Compare command with "exit"
    CMP r0, #0                          @ If equal, execute do_exit
    BEQ do_exit

    @ -- check for "hex" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_hex                    @ Load address of "hex" command
    BL strcmp                           @ Compare command with "hex"
    CMP r0, #0                          @ If equal, execute do_hex  
    BEQ do_hex

    @ -- check for "avg" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_avg                    @ Load address of "avg" command
    BL strcmp                           @ Compare command with "avg"    
    CMP r0, #0                          @ If equal, execute do_avg
    BEQ do_avg

    @ -- check for "echo" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_echo                   @ Load address of "echo" command
    BL strcmp                           @ Compare command with "echo"
    CMP r0, #0                          @ If equal, execute do_echo
    BEQ do_echo

    @ -- check for "add" command --
    LDR r1, =argv                       @ Load address of argv
    LDR r0, [r1]                        @ Load first argument (command)
    LDR r1, =cmd_add                    @ Load address of "add" command
    BL strcmp                           @ Compare command with "add"
    CMP r0, #0                          @ If equal, execute do_add
    BEQ do_add

    @ If no command matched, print unknown command message
    LDR r0, =msg_unknown
    BL print_string                     @ Print "Unknown command."
    B shell_loop                        @ Loop back to prompt


@ ======================================================================================
@                             FUNCTION: input_too_long
@ ======================================================================================
input_too_long:
    LDR r0, =msg_input_long             @ Load error message
    BL print_string                     @ Print "Error: Input too long."

@ Optionally consume rest of line
@ ------------------------------------------------------------------------------------
clear_input:
    LDR r0, =input_buffer               @ Load input buffer address
    MOV r1, #128                        @ Set max size to read
    BL read_input                       @ Read input to clear buffer

    LDR r1, =argc                       @ Load address of argc
    LDR r0, [r1]                        @ Load argc value into r0
    CMP r0, #0                          @ Check if argc is null
    BNE clear_input                     @ loop back to clear input
@ ------------------------------------------------------------------------------------
    B shell_loop                        @ If no arguments left, loop back to prompt




@ ======================================================================================
@                         COMMAND HANDLERS (do_<command>)
@ ======================================================================================

@ --- hello ---
do_hello:
    LDR r0, =msg_hello                  @ load hello message
    BL print_string                     @ print "Hello World!"
    B shell_loop                        @ loop back to prompt

@ --- help ---
do_help:
    LDR r0, =msg_help                   @ load help message
    BL print_string                     @ print help message
    B shell_loop                        @ loop back to prompt

@ --- clear ---
do_clear:
    LDR r0, =clear_seq                  @ load clear sequence
    BL print_string                     @ print clear sequence to clear terminal
    B shell_loop                        @ loop back to prompt

@ --- exit ---
do_exit:
    LDR r0, =msg_exit                   @ load exit message
    BL print_string                     @ print "Exiting shell..."
    @ Exit the shell
    MOV r7, #1                          @ syscall number for exit
    MOV r0, #0                          @ exit code 0
    SWI 0                               @ make syscall to exit

@ ======================================================================================
@  --- hex --- [ Converts a decimal to hexadecimal string ]
@ ======================================================================================
do_hex:
    PUSH {r0-r5, lr}                    @ Save registers
    LDR r1, =argv                       @ Load address of argv
    LDR r1, [r1, #4]                    @ Load second argument (argv[1])
    MOV r0, r1                          @ Move argument to r0 for parse_int
    BL parse_int                        @ Convert string to integer in r0

    @ convert integer in r0 to hex string
    MOV r1, r0                          @ r1 = number to convert
    LDR r0, =hex_buffer                 @ Load address of hex_buffer
    BL int_to_hex                       @ Convert integer to hex string in r0

    @ Print the hex string
    LDR r0, =hex_prefix                 @ Load hex prefix
    BL print_string                     @ Print "Hex: 0x"
    
    LDR r0, =hex_buffer                 @ Load address of hex_buffer
    BL print_string                     @ Print the hex string  

    LDR r0, =newline                    @ Load newline character
    BL print_string                     @ Print newline

    @ Cleanup and return to shell loop
    POP {r0-r5, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell


@ ======================================================================================
@ --- avg --- [ Calculates average of up to 7 numbers ]
@ ======================================================================================
do_avg:
    PUSH {r4-r8, lr}                    @ Save registers

    LDR r0, =argc                       @ Load address of argc
    LDR r7, [r0]                        @ r7 = argc (value of argument count)

    @ Check for valid number of arguments
    CMP r7, #2                          @ Need at least: avg n1
    BLT avg_error                       @ If less than 2, handle error  

    CMP r7, #9                          @ Limit: 1 command + 7 numbers + null = 9 tokens
    BGT avg_too_many                    @ Handle too many arguments

avg_loop_start:
    MOV r5, #1                          @ r5 = i = 1 (start from first number)
    MOV r6, #0                          @ r6 = sum = 0 (initialize sum)
    LDR r4, =argv                       @ r4 = base address of argv

@ ---------------------------------------------------------------------------------
avg_loop:
    CMP r5, r7                          @ Check if i < argc
    BGE avg_calculate                   @ If i >= argc, go to average calculation

    LDR r1, [r4, r5, LSL #2]            @ Load argument argv[i] into r1 
                                        @Load memory at r4 + (r5 * 4) address into r1
    MOV r0, r1                          @ Move argument to r0 for parse_int
    BL parse_int                        @ Convert string to integer in r0
    @ r0 now contains the integer value

    @ --- Scale by 1000 for fixed-point math ---
    MOV r1, #1000                       @ r1 = scaling factor (1000)
    MOV r3, r0                          @ r3 = original number
    MUL r0, r3, r1                      @ r0 = scaled value (original * 1000)
    ADD r6, r6, r0                      @ r6 = sum + scaled value

    ADD r5, r5, #1                      @ Increment index i
    B avg_loop                          @ Loop back to process next number
@ ---------------------------------------------------------------------------------

avg_calculate:
    @ At this point, r6 is the scaled sum (e.g., 15 * 1000 = 15000)
    MOV r0, r6                          @ r0 = dividend = scaled sum
    SUB r1, r7, #1                      @ r1 = divisor = count of numbers (argc - 1)
    BL divmod                           @ Call divmod to get quotient and remainder
                                        @ r0 = quotient (whole part), r2 = remainder (fractional part)
    MOV r8, r0                          @ r8 = scaled average (whole part)

    @ separate the whole and fractional parts of the scaled average
    @ Whole part = 7500 / 1000 = 7
    @ Frac part  = 7500 % 1000 = 500
    @ r0 = whole part, r2 = fractional part
    @ r8 now contains the scaled average (whole part)

    MOV r0, r8                          @ r0 = whole part of average
    MOV r1, #1000                       @ r1 = divisor for fractional part
    BL divmod                           @ Call divmod to get whole and fractional parts
                                        @ r0 = whole part, r2 = fractional part (scaled by 1000

    @ --- Print the results ---
    PUSH {r0, r2}                       @ Save whole part in r0, fractional part in r2 in stack
    LDR r0, =avg_prefix                 @ Load average prefix
    BL print_string                     @ Print "Avg: "
    POP {r0, r2}                        @ Restore whole part in r0, fractional part in r2

    @ Print whole part
    MOV r8, r2                          @ use r8 to preserve fractional part
    MOV r1, r0                          @ r1 = whole part (from r0)
    LDR r0, =int_buffer                 @ Load address of int_buffer
    BL int_to_str                       @ Convert whole part to string
                                        @ int_to_str returns start of string in r0
    BL print_string                     @ Print the whole part string

    @ Print decimal point
    MOV r0, #'.'                        @ Load decimal point character
    BL print_char                       @ Print decimal point

    @ Print fractional part with leading zeros, using r8 which was preserved
    CMP r8, #100                        @ Check if fractional part >= 100
    BGE convert_fractional_part         @ Skip if >= 100
    MOV r0, #'0'                        @ Print leading zero
    BL print_char

check_leading_zero_2:
    CMP r8, #10                         @ Check if fractional part >= 10
    BGE convert_fractional_part         @ Skip if >= 10
    MOV r0, #'0'                        @ Print second leading zero
    BL print_char

convert_fractional_part:
    MOV r1, r8                          @ r1 = fractional part (from r8)
    LDR r0, =int_buffer                 @ Load address of int_buffer
    BL int_to_str                       @ Convert fractional part to string
    @ int_to_str returns start of string in r0
    BL print_string                     @ Print the fractional part string  

    LDR r0, =newline                    @ Load newline character
    BL print_string                     @ Print newline

    B avg_done                          @ Go to the cleanup

@ Handle errors for avg command
avg_too_many:
    LDR r0, =msg_toomany                @ Load error message
    BL print_string                     @ Print "Error: Too many arguments."
    B avg_done                          @ Go to cleanup
avg_error:
    LDR r0, =msg_unknown                @ Load error message
    BL print_string                     @ Print "Unknown command."

@ Cleanup and return to shell loop
avg_done:
    POP {r4-r8, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell

@ ======================================================================================
@ --- echo --- [ Reprints all tokens after "echo" ]
@ ======================================================================================
do_echo:
    PUSH {r0-r6, lr}                    @ Save registers
    LDR r0, =argc                       @ Load address of argc
    LDR r5, [r0]                        @ r5 = argc (number of arguments)
    CMP r5, #1                          @ Check if argc is 1 (only "echo" command)
    BLE echo_done                       @ If argc <= 1, nothing to echo, go to done

echo_loop_start:
    MOV r4, #1                          @ r4 = i = 1 (start from first argument after "echo")
    LDR r6, =argv                       @ r6 = base address of argv

@ ---------------------------------------------------------------------------------
echo_loop:
    CMP r4, r5                          @ Check if i < argc
    BGE echo_done                       @ If i >= argc, go to done

    LDR r0, [r6, r4, LSL #2]            @ Load argument argv[i] into r0
                                        @ Load memory at r6 + (r4 * 4) address into r0
    BL print_string                     @ Print the argument string

    ADD r4, r4, #1                      @ Increment index i
    CMP r4, r5                          @ Check if i < argc 
    BGE echo_done                       @ If i >= argc, go to done

    MOV r0, #' '                        @ print space between words
    BL print_char                       

    B echo_loop                         @ Loop back to print next argument
@ ---------------------------------------------------------------------------------
echo_done:
    LDR r0, =newline                    @ Load newline character    
    BL print_string                     @ Print newline

    POP {r0-r6, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell

@ ======================================================================================
@ --- add --- [ Adds up to 7 numbers ]
@ ======================================================================================

do_add:
    PUSH {r0-r7, lr}                    @ Save registers
    LDR r0, =argc                       @ Load address of argc
    LDR r7, [r0]                        @ r7 = argc (number of arguments)

    @ Check for valid number of arguments
    CMP r7, #2                          @ Check if argc is 2 (only "add" command)
    BLT add_error                       @ If less than 2, handle error

    CMP r7, #8                          @ Limit: 1 command + 7 numbers = 8 tokens
    BLE add_loop_start

    LDR r0, =msg_toomany                @ Load error message
    BL print_string                     @ Print "Error: Too many arguments."

    POP {r0-r7, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell

add_loop_start:
    MOV r5, #1                          @ r5 = i = 1 (start from first number)
    MOV r6, #0                          @ r6 = sum = 0 (initialize sum)
    LDR r4, =argv                       @ r4 = base address of argv

@ ---------------------------------------------------------------------------------
add_loop:
    CMP r5, r7                          @ Check if i < argc
    BGE add_done                        @ If i >= argc, go to add_done

    LDR r1, [r4, r5, LSL #2]            @ Load argument argv[i] into r1
                                        @ Load memory at r4 + (r5 * 4) address into r1
    MOV r0, r1                          @ Move argument to r0 for parse_int
    BL parse_int                        @ Convert string to integer in r0
    ADD r6, r6, r0                      @ r6 = sum + current number

    ADD r5, r5, #1                      @ Increment index i
    B add_loop                          @ Loop back to process next number
@ ---------------------------------------------------------------------------------

add_done:
    MOV r1, r6                          @ r1 = sum (from r6)
    LDR r0, =int_buffer                 @ Load address of int_buffer
    BL int_to_str                       @ Convert sum to string in r0
                                        @ int_to_str returns start of string in r0

    MOV r1, r0                          @ r1 = pointer to sum string
    LDR r0, =sum_prefix                 @ Load sum prefix
    BL print_string                     @ Print "Sum: "

    MOV r0, r1                          @ r0 = pointer to sum string
    BL print_string                     @ Print the sum string

    LDR r0, =newline                    @ Load newline character
    BL print_string                     @ Print newline

    POP {r0-r7, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell

add_error:
    LDR r0, =msg_unknown                @ Load error message
    BL print_string                     @ Print "Unknown command."

    POP {r0-r7, lr}                     @ Restore registers
    B shell_loop                        @ Loop back to shell


@ ==================================================================================
@                               FUNCTION: print_string
@  Description  :     Prints a null-terminated string pointed to by r0
@  Arguments    :     r0 – pointer to string
@ ===================================================================================
print_string:
    PUSH {r1, r2, r7, lr}               @ Save registers

    MOV r1, r0                          @ r1 = pointer to string
    BL string_length                    @ Get length of string in r0 to r0

    @ this Syscall will write the string pointed to by r1 to stdout
    @ -------------------------------------------------------------------
    MOV r2, r0                          @ r2 = length of string 
    MOV r0, #1                          @ r0 = file descriptor (stdout)
    MOV r7, #4                          @ syscall number for write
    SWI 0                               @ Make syscall to write string  
    @ -------------------------------------------------------------------

    POP {r1, r2, r7, lr}                @ Restore registers
    BX lr                               @ Return from function


@ ===================================================================================
@                               FUNCTION: print_char
@  Description  :       Prints a single ASCII character in r0
@ ====================================================================================
print_char:
    PUSH {r1, r7, lr}                   @ Save registers
    SUB sp, sp, #1                      @ Allocate 1 byte on stack for character

    STRB r0, [sp]                       @ Store character in stack
    MOV r1, sp                          @ r1 = pointer to character in stack

    @ this Syscall will write the character pointed to by r1 to stdout
    @ -------------------------------------------------------------------
    MOV r0, #1                          @ r0 = file descriptor (stdout)
    MOV r2, #1                          @ r2 = length of character (1 byte)
    MOV r7, #4                          @ syscall number for write
    SWI 0                               @ Make syscall to write character
    @ -------------------------------------------------------------------

    @ Clean up stack and restore registers
    ADD sp, sp, #1                      @ Clean up stack by removing 1 byte
    POP {r1, r7, lr}                    @ Restore registers
    BX lr                               @ Return from function


@ ===================================================================================
@                               FUNCTION: read_input
@  Description  :       Reads input from stdin (fd 0) into buffer at r0 with size r1
@  Returns      :       r0 – number of bytes read
@ ====================================================================================
read_input:
    PUSH {r1, r2, r7, lr}               @ Save registers

    MOV r2, r1                          @ r2 = size of buffer (max bytes to read)

    @ this Syscall will read input from stdin (fd 0) into buffer pointed to by r0
    @ -------------------------------------------------------------------
    MOV r1, r0                          @ r1 = pointer to input buffer
    MOV r0, #0                          @ r0 = file descriptor (stdin)
    MOV r7, #3                          @ syscall number for read
    SWI 0                               @ Make syscall to read input
    @ -------------------------------------------------------------------
    
    @ r0 now contains the number of bytes read

    POP {r1, r2, r7, lr}                @ Restore registers
    BX lr                               @ Return from function  


@ ==================================================================================
@                               FUNCTION: string_length
@  Description  :       Returns length of null-terminated string at r0
@ ===================================================================================
string_length:          
    PUSH {r1, lr}                       @ Save registers
    MOV r1, #0                          @ r1 = length counter

@ ---------------------------------------------------------------------------------
loop_len:
    LDRB r2, [r0, r1]                   @ Load byte from string at r0 + r1
    CMP r2, #0                          @ Check for null terminator
    BEQ done_len                        @ If null terminator, exit loop
    ADD r1, r1, #1                      @ Increment length counter
    B loop_len                          @ Loop back to check next byte
@ ---------------------------------------------------------------------------------
done_len:
    MOV r0, r1                          @ r0 = length of string
    POP {r1, lr}                        @ Restore registers
    BX lr                               @ Return from function


@ ==================================================================================
@                               FUNCTION: strcmp
@  Description  :       Compares strings r0 and r1
@  Returns      :       r0 = 0 if equal, 1 if not equal
@ ==================================================================================
strcmp:
    PUSH {r2, r3, lr}                   @ Save registers

@ ---------------------------------------------------------------------------------
loop_cmp:
    LDRB r2, [r0], #1                   @ Load byte from string at r0 and increment r0  
    LDRB r3, [r1], #1                   @ Load byte from string at r1 and increment r1

    @ Check if both characters are equal
    CMP r2, r3                          @ Compare characters
    BNE not_equal                       @ If not equal, branch to not_equal

    CMP r2, #0                          @ Check for null terminator
    BNE loop_cmp                        @ If not null, continue comparing
@ ---------------------------------------------------------------------------------
    @ strings are equal, set r0 to 0
    MOV r0, #0                          

    POP {r2, r3, lr}                    @ Restore registers
    BX lr                               @ Return from function  
not_equal:
    MOV r0, #1                          @ strings are not equal, set r0 to 1
    POP {r2, r3, lr}                    @ Restore registers
    BX lr                               @ Return from function

@ ==================================================================================
@                               FUNCTION: trim_newline
@  Description  :       Removes newline character from end of input_buffer
@                       Replaces it with null terminator
@ ===================================================================================
trim_newline:
    PUSH {r0, r1, r2, lr}               @ Save registers
    LDR r0, =input_buffer               @ Load address of input buffer
    MOV r1, #0                          @ r1 = index for trimming

@ ---------------------------------------------------------------------------------
loop_trim:
    LDRB r2, [r0, r1]                   @ Load byte from input buffer at r0 + r1
    CMP r2, #0                          @ Check for end of string   
    BEQ done_trim                       @ If end of string, exit loop

    @ ASCII value for newline is 10
    CMP r2, #10                         @ Check for newline character
    BNE next_trim                       @ If not newline, continue
    @ ASCI value for null terminator is 0
    MOV r2, #0                          @ If newline, replace newline with null terminator

    STRB r2, [r0, r1]                   @ Store null terminator in place of newline
    B done_trim                         @ Exit loop
next_trim:
    ADD r1, r1, #1                      @ Increment index
    B loop_trim                         @ Loop back to check next character
@ ---------------------------------------------------------------------------------

done_trim:
    POP {r0, r1, r2, lr}                @ Restore registers
    BX lr                               @ Return from function  

@ ==================================================================================
@                               FUNCTION: parse_input
@  Description  :       Tokenizes input_buffer into argv array and sets argc
@ ===================================================================================
parse_input:
    PUSH {r0-r5, lr}                    @ Save registers
    LDR r0, =input_buffer               @ Load address of input buffer
    LDR r1, =argv                       @ Load address of argv array
    MOV r2, #0                          @ r2 = argument count (argc)
    MOV r3, #0                          @ r3 = in_token flag (0 = not in token, 1 = in token)
    MOV r4, #0                          @ r4 = index for input_buffer

@ ---------------------------------------------------------------------------------
    @ Loop through each character in input_buffer
token_loop:
    LDRB r5, [r0, r4]                   @ Load byte from input buffer at r0 + r4
    CMP r5, #0                          @ Check for end of string
    BEQ token_done                      @ If end of string, exit loop

    CMP r5, #' '                        @ Check for space
    BEQ token_space                     @ If space, handle tokenization
    CMP r5, #10                         @ Check for newline
    BEQ token_space                     @ If newline, handle tokenization
    CMP r3, #0                          @ Check if not in a token
    BNE token_skip                      @ If already in a token, skip to token_skip

    ADD r6, r0, r4                      @ r6 = address of current character
    STR r6, [r1, r2, LSL #2]            @ Store pointer to token in argv array
    ADD r2, r2, #1                      @ Increment argument count (argc)   
    MOV r3, #1                          @ Set in_token flag to 1 (in a token)
    B token_skip                        @ Skip to token_skip

token_space:
    CMP r3, #1                          @ Check if in a token
    BNE token_skip                      @ If not in a token, skip to token_skip
    MOV r5, #0                          @ Replace space with null terminator
    STRB r5, [r0, r4]                   @ Store null terminator in place of space
    MOV r3, #0                          @ Set in_token flag to 0 (not in a token)

token_skip:
    ADD r4, r4, #1                      @ Move to next character
    B token_loop                        @ Loop back to check next character
@ ---------------------------------------------------------------------------------
token_done:
    LDR r1, =argc                       @ Load address of argc
    STR r2, [r1]                        @ Store argument count (argc) in memory
    POP {r0-r5, lr}                     @ Restore registers
    BX lr                               @ Return from function

@ ==================================================================================
@                               FUNCTION: parse_int
@  Description  :       Converts ASCII number string to integer
@  Returns      :       r0 = integer
@ ==================================================================================
parse_int:
    PUSH {r1, r2, r3, lr}               @ Save registers
    MOV r1, #0                          @ r1 = result (integer)

@ ----------------------------------------------------------------------------------
    @ Loop through each character in the input string
parse_int_loop:
    LDRB r2, [r0], #1                   @ Load byte from input buffer at r0 and increment r0
    CMP r2, #0                          @ Check for end of string
    BEQ parse_int_done                  @ If end of string, exit loop

    @ Check if character is not a digit
    CMP r2, #'0'                        @ Check if character is less than '0'
    BLT parse_int_done          
    CMP r2, #'9'                        @ Check if character is greater than '9'
    BGT parse_int_done
    
    @ Convert ASCII character to integer          
    SUB r2, r2, #'0'                    @ Convert ASCII to integer (0-9)
    MOV r3, r1                          @ r3 = current result
    LSL r1, r1, #3                      @ r1 = r1 * 8 
    ADD r1, r1, r3                      @ r1 = r1 * 9 
    ADD r1, r1, r3                      @ r1 = r1 * 10 
    ADD r1, r1, r2                      @ r1 = r1 * 10 + current digit
    B parse_int_loop                    @ Loop back to process next character
@ ---------------------------------------------------------------------------------
parse_int_done:         
    MOV r0, r1                          @ r0 = result (integer)
    POP {r1, r2, r3, lr}                @ Restore registers
    BX lr                               @ Return from function

@ ==================================================================================
@                               FUNCTION: int_to_hex
@  Description  :       Converts integer in r1 to hex string in r0
@  Returns      :       r0 = pointer to hex string
@ ===================================================================================
int_to_hex:
    PUSH {r2-r6, lr}                    @ Save registers
    MOV r2, r1                          @ r2 = number to convert (in r1)
    MOV r3, #28                         @ r3 = shift amount (28 bits for 8 hex digits)
    MOV r4, r0                          @ r4 = buffer address (where to write hex string)

@ ---------------------------------------------------------------------------------
    @ Convert integer to hex string
hex_digit_loop:     
    MOV r5, r2                          @ r5 = current number to convert
    LSR r5, r5, r3                      @ Shift right by r3 bits to get the next hex digit
    AND r5, r5, #0xF                    @ Mask to get the last 4 bits (hex digit)
    CMP r5, #10                         @ Check if digit is less than 10
    ADDLT r5, r5, #'0'                  @ If 0-9, convert to ASCII '0'-'9'
    ADDGE r5, r5, #'A' - 10             @ If 10-15, convert to ASCII 'A'-'F'
    STRB r5, [r4], #1                   @ Store the hex digit in buffer and increment pointer
    SUBS r3, r3, #4                     @ Decrement shift amount by 4 bits
    BGE hex_digit_loop                  @ Loop back if r3 >= 0 (more digits to process)
@ ---------------------------------------------------------------------------------

    MOV r5, #0                          @ r5 = null terminator
    STRB r5, [r4]                       @ Store null terminator at the end of hex string

    POP {r2-r6, lr}                     @ Restore registers
    BX lr                               @ Return from function

@ ==================================================================================
@                               FUNCTION: int_to_str
@  Description  :       Converts integer (r1) to string (into buffer r0)
@  Returns      :       r0 = pointer to start of converted string
@ ===================================================================================
int_to_str:
    PUSH {r1-r5, lr}                    @ Save registers
    MOV r3, r0                          @ r3 = buffer address (where to write string)
    MOV r2, r1                          @ r2 = number to convert (in r1)

    @ Check if number is zero
    ADD r4, r3, #11                     @ r4 = write pointer (end of buffer)
    MOV r5, #0                          @ r5 = digit count (used to track where to write)
    STRB r5, [r4], #1                   @ initialize write pointer with null terminator

@ ---------------------------------------------------------------------------------
    @ Loop to convert number to string
int_to_str_loop:                
    MOV r0, r2                          @ r0 = dividend (number to convert)
    MOV r1, #10                         @ r1 = divisor (10 for decimal)
    BL divmod                           @ Call divmod to get quotient and remainder
    @ r0 = quotient, r2 = remainder

    @ Convert remainder to ASCII character
    ADD r2, r2, #'0'                    @ Convert remainder to ASCII ('0' = 48)
    SUB r4, r4, #1                      @ Move write pointer back by 1 byte
    STRB r2, [r4]                       @ Store ASCII character in buffer

    MOV r2, r0                          @ r2 = quotient (next number to process)
    CMP r2, #0                          @ Check if quotient is zero
    BNE int_to_str_loop                 @ If not zero, continue looping
@ ---------------------------------------------------------------------------------
    MOV r0, r4                          @ r0 = pointer to start of string
    POP {r1-r5, lr}                     @ Restore registers
    BX lr                               @ Return from function



@ ==================================================================================
@                               FUNCTION: divmod
@  Description  :       Performs division (r0 / r1)
@  Returns      :       r0 = quotient
@                       r2 = remainder
@ ===================================================================================
divmod:
    PUSH {r4, lr}                       @ Save registers    
    MOV r2, #0                          @ r2 = quotient (initialize to 0)
    MOV r3, r1                          @ r3 = divisor (in r1)

@ ---------------------------------------------------------------------------------
    @ Loop to perform division
divmod_loop:                
    CMP r0, r3                          @ Compare dividend (r0) with divisor (r3)
    BLT divmod_done                     @ If dividend < divisor, exit loop
    SUB r0, r0, r3                      @ Subtract divisor from dividend
    ADD r2, r2, #1                      @ Increment quotient
    B divmod_loop                       @ Loop back to continue division
@ ---------------------------------------------------------------------------------
    @ At this point, r0 contains the remainder (dividend % divisor)
divmod_done:                
    MOV r4, r0                          @ r4 = remainder (in r0)
    MOV r0, r2                          @ r0 = quotient (in r2)
    MOV r2, r4                          @ r2 = remainder (in r4)
    POP {r4, lr}                        @ Restore registers
    BX lr                               @ Return from function

@ ===================================================================================
@                               SECTION: .note.GNU-stack
@  Prevents warnings about missing stack executable flag
@ ====================================================================================
.section .note.GNU-stack,"",%progbits       

@ ===================================================================================
