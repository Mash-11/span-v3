;======================================================
;Name:"MARTIN AFFUL"
;Index Number:8984723
;Project:A palindromic String Checker
;======================================================

;===============================================================================
; DATA SECTION - Contains initialized data (strings, constants)
;===============================================================================
section .data
    ; Original greeting messages with newline character (ASCII 10)
    welcomegreeting db "WELCOME TO THE PALINDROMER",10,0    ; Welcome message + newline + null terminator
    askname db "ENTER YOUR NAME: ",0                        ; Name prompt (no newline for inline input)
    palindrome db "ENTER YOUR PALINDROME: ",0               ; Palindrome prompt 
    rating db "HOW WOULD YOU RATE THE PALINDROMER ON A SCALE OF 1-10: ",0  ; Rating prompt
    sendoff db "THANKS FOR USING THE PALINDROMER",10,0      ; Exit message + newline + null terminator

    ; New messages for enhanced functionality
    hello_msg db "Hello, ",0                                ; Greeting prefix
    newline db 10,0                                         ; Standalone newline character
    
    ; Result messages with visual indicators
    is_palindrome_msg db "✓ YES! That's a palindrome!",10,0     ; Success message
    not_palindrome_msg db "✗ NO! That's not a palindrome.",10,0 ; Failure message

;===============================================================================
; BSS SECTION - Contains uninitialized data (buffers, variables)
;===============================================================================
section .bss
    ; Input buffers - resb means "reserve bytes"
    string resb 100         ; Buffer for palindrome input (increased size for longer strings)
    rate resb 10           ; Buffer for rating input (increased for safety)
    name resb 50           ; Buffer for name input (increased size)
    
    ; New variable to store string length - resq means "reserve quad word" (8 bytes)
    string_len resq 1      ; 64-bit variable to store the length of input string

;===============================================================================
; TEXT SECTION - Contains the actual program code
;===============================================================================
section .text
    global _start          ; Make _start visible to linker (entry point)

;===============================================================================
; MAIN PROGRAM - The execution starts here
;===============================================================================
_start:
    ; Program flow: Display welcome → Get name → Greet user → Get palindrome → Check it → Get rating → Exit
    call _displaywelcomegreeting    ; Show welcome message
    call _displayaskname            ; Ask for user's name
    call _getaskname                ; Get the name from user
    call _greet_user                ; Greet user by name
    call _displaypalindrome         ; Ask for palindrome string
    call _getpalindrome             ; Get palindrome from user
    call _check_palindrome          ; Check if it's actually a palindrome
    call _displayrating             ; Ask for rating
    call _getrating                 ; Get rating from user
    call _displaysendoff            ; Show goodbye message
    
    ; Exit the program gracefully
    mov rax, 60                     ; System call number for sys_exit
    mov rdi, 0                      ; Exit status (0 = success)
    syscall                         ; Make system call to exit

;===============================================================================
; DISPLAY FUNCTIONS - These functions print messages to the screen
;===============================================================================

_displaywelcomegreeting:
    ; Display the welcome message
    mov rax, 1                      ; System call number for sys_write
    mov rdi, 1                      ; File descriptor (1 = stdout, screen output)
    mov rsi, welcomegreeting        ; Address of string to print
    mov rdx, 28                     ; Number of bytes to write (27 chars + newline)
    syscall                         ; Make the system call
    ret                             ; Return to caller

_displayaskname:
    ; Display the name prompt
    mov rax, 1                      ; sys_write system call
    mov rdi, 1                      ; stdout file descriptor
    mov rsi, askname                ; Address of "ENTER YOUR NAME: " string
    mov rdx, 17                     ; Length: 16 characters + space
    syscall                         ; Execute system call
    ret                             ; Return to calling function

_displaypalindrome:
    ; Display the palindrome prompt
    mov rax, 1                      ; sys_write system call number
    mov rdi, 1                      ; stdout (standard output)
    mov rsi, palindrome             ; Address of palindrome prompt string
    mov rdx, 23                     ; Length of the prompt string
    syscall                         ; Make system call
    ret                             ; Return to main program

_displayrating:
    ; Display the rating prompt - FIXED VERSION
    mov rsi, rating                 ; Load address of rating string
    call _print_string              ; Use the utility function to calculate length automatically
    ret                             ; Return control to caller

_displaysendoff:
    ; Display the goodbye message
    mov rax, 1                      ; sys_write system call number
    mov rdi, 1                      ; stdout file descriptor
    mov rsi, sendoff                ; Address of sendoff message
    mov rdx, 34                     ; Length including newline
    syscall                         ; Make system call
    ret                             ; Return to main

;===============================================================================
; INPUT FUNCTIONS - These functions get input from the user
;===============================================================================

_getaskname:
    ; Get the user's name from keyboard input
    mov rax, 0                      ; System call number for sys_read
    mov rdi, 0                      ; File descriptor (0 = stdin, keyboard input)
    mov rsi, name                   ; Buffer address where input will be stored
    mov rdx, 50                     ; Maximum number of bytes to read
    syscall                         ; Make system call to read input
    
    ; Clean up the input by removing newline character
    call _remove_newline_name       ; Remove the newline that user pressed
    ret                             ; Return to main program

_getpalindrome:
    ; Get the palindrome string from user
    mov rax, 0                      ; sys_read system call number
    mov rdi, 0                      ; stdin (standard input from keyboard)
    mov rsi, string                 ; Buffer to store the palindrome string
    mov rdx, 100                    ; Maximum bytes to read (increased buffer)
    syscall                         ; Execute system call
    
    ; Process the input string
    call _remove_newline_string     ; Remove newline and calculate length
    ret                             ; Return to caller

_getrating:
    ; Get the user's rating
    mov rax, 0                      ; sys_read system call
    mov rdi, 0                      ; stdin file descriptor
    mov rsi, rate                   ; Buffer for rating input
    mov rdx, 10                     ; Maximum bytes to read
    syscall                         ; Make the system call
    ret                             ; Return to main

;===============================================================================
; UTILITY FUNCTIONS - Helper functions for string processing
;===============================================================================

_print_string:
    ; Generic function to print any null-terminated string
    ; Input: rsi = address of string to print
    
    push rsi                        ; Save string address on stack (backup)
    call _strlen                    ; Calculate length of string (result in rax)
    mov rdx, rax                    ; Move length to rdx (required for sys_write)
    pop rsi                         ; Restore string address from stack
    
    ; Now print the string
    mov rax, 1                      ; sys_write system call number
    mov rdi, 1                      ; stdout file descriptor
    ; rsi already contains string address
    ; rdx already contains string length
    syscall                         ; Execute the write system call
    ret                             ; Return to caller

_strlen:
    ; Calculate the length of a null-terminated string
    ; Input: rsi = address of string
    ; Output: rax = length of string
    
    mov rax, 0                      ; Initialize counter to zero
.loop:
    cmp byte [rsi + rax], 0         ; Compare byte at (string_address + counter) with 0
                                    ; [rsi + rax] means: memory at address (rsi + rax)
                                    ; byte specifies we're checking 1 byte
    je .done                        ; Jump to .done if we found null terminator (end of string)
    inc rax                         ; Increment counter (move to next character)
    jmp .loop                       ; Jump back to start of loop
.done:
    ret                             ; Return with length in rax register

_remove_newline_name:
    ; Remove newline character from name input and replace with null terminator
    mov rcx, 0                      ; Initialize loop counter to 0
.loop:
    cmp byte [name + rcx], 10       ; Check if current character is newline (ASCII 10)
    je .found                       ; Jump to .found if we found the newline
    cmp byte [name + rcx], 0        ; Check if current character is null terminator
    je .done                        ; Jump to .done if we reached end of string
    inc rcx                         ; Move to next character position
    cmp rcx, 50                     ; Safety check: don't go beyond buffer size
    jl .loop                        ; Jump back to loop if counter < 50
    jmp .done                       ; Exit if we've checked all characters
.found:
    mov byte [name + rcx], 0        ; Replace newline with null terminator
.done:
    ret                             ; Return to caller

_remove_newline_string:
    ; Remove newline from palindrome string and store its length
    mov rcx, 0                      ; Initialize character counter
.loop:
    cmp byte [string + rcx], 10     ; Check if current character is newline (ASCII 10)
    je .found                       ; Jump if found newline character
    cmp byte [string + rcx], 0      ; Check if reached end of string (null terminator)
    je .done                        ; Jump to done if end of string
    inc rcx                         ; Move to next character
    cmp rcx, 100                    ; Safety check against buffer overflow
    jl .loop                        ; Continue loop if within bounds
    jmp .done                       ; Exit if reached maximum
.found:
    mov byte [string + rcx], 0      ; Replace newline with null terminator
    mov [string_len], rcx           ; Store the string length in our variable
.done:
    ret                             ; Return to caller

_greet_user:
    ; Print a personalized greeting using the user's name
    
    ; Print "Hello, "
    mov rsi, hello_msg              ; Load address of "Hello, " string
    call _print_string              ; Print it using our utility function
    
    ; Print the user's name
    mov rsi, name                   ; Load address of user's name
    call _print_string              ; Print the name
    
    ; Print a newline for formatting
    mov rsi, newline                ; Load address of newline character
    call _print_string              ; Print newline
    ret                             ; Return to main program

;===============================================================================
; PALINDROME CHECKING LOGIC - The core algorithm
;===============================================================================

_check_palindrome:
    ; Main palindrome checking function
    ; Algorithm: Compare characters from both ends moving toward center
    
    ; First, convert string to lowercase for case-insensitive comparison
    call _to_lowercase              ; Convert all uppercase letters to lowercase
    
    ; Get the length of our string
    mov rcx, [string_len]           ; Load string length from memory into rcx
                                    ; [string_len] means: get the value stored at string_len address
    
    ; Handle edge cases: empty string or single character
    cmp rcx, 1                      ; Compare length with 1
    jle .is_palindrome              ; Jump if length <= 1 (empty or single char = palindrome)
    
    ; Set up two pointers for comparison
    mov rsi, string                 ; rsi = pointer to start of string
    mov rdi, string                 ; rdi = pointer to end of string
    add rdi, rcx                    ; Move rdi to end: start_address + length
    dec rdi                         ; Move back one position (last actual character)
    
    ; Main comparison loop
.compare_loop:
    cmp rsi, rdi                    ; Compare start pointer with end pointer
    jge .is_palindrome              ; If pointers met or crossed, it's a palindrome
    
    mov al, [rsi]                   ; Load character from start position into al register
                                    ; al is the lower 8 bits of rax (perfect for single character)
    mov bl, [rdi]                   ; Load character from end position into bl register
                                    ; bl is the lower 8 bits of rbx
    
    cmp al, bl                      ; Compare the two characters
    jne .not_palindrome             ; Jump to "not palindrome" if characters are different
    
    inc rsi                         ; Move start pointer forward (toward center)
    dec rdi                         ; Move end pointer backward (toward center)
    jmp .compare_loop               ; Continue the comparison loop

.is_palindrome:
    ; String is a palindrome - print success message
    mov rsi, is_palindrome_msg      ; Load address of success message
    call _print_string              ; Print the success message
    ret                             ; Return to main program

.not_palindrome:
    ; String is not a palindrome - print failure message
    mov rsi, not_palindrome_msg     ; Load address of failure message
    call _print_string              ; Print the failure message
    ret                             ; Return to main program

_to_lowercase:
    ; Convert all uppercase letters in the string to lowercase
    ; This makes palindrome checking case-insensitive
    
    mov rsi, string                 ; Point to start of string
    mov rcx, [string_len]           ; Load string length for loop counter
    
.loop:
    cmp rcx, 0                      ; Check if we've processed all characters
    je .done                        ; Jump to done if counter reached 0
    
    mov al, [rsi]                   ; Load current character into al register
    
    ; Check if character is uppercase letter (A-Z)
    cmp al, 'A'                     ; Compare with 'A' (ASCII 65)
    jl .next                        ; Jump to next if less than 'A' (not uppercase)
    cmp al, 'Z'                     ; Compare with 'Z' (ASCII 90)
    jg .next                        ; Jump to next if greater than 'Z' (not uppercase)
    
    ; Character is uppercase - convert to lowercase
    add al, 32                      ; Add 32 to convert: 'A' + 32 = 'a', 'B' + 32 = 'b', etc.
                                    ; This works because lowercase letters are 32 positions after uppercase in ASCII
    mov [rsi], al                   ; Store the converted character back to memory
    
.next:
    inc rsi                         ; Move to next character in string
    dec rcx                         ; Decrease remaining character count
    jmp .loop                       ; Continue with next character
    
.done:
    ret                             ; Return to caller

;===============================================================================
; REGISTER USAGE SUMMARY:
; rax - System call numbers, return values, counters, character operations
; rsi - String addresses, source pointers for operations
; rdi - File descriptors, destination pointers for operations  
; rdx - Byte counts for system calls
; rcx - Loop counters, string lengths
; al  - Single character operations (lower 8 bits of rax)
; bl  - Single character operations (lower 8 bits of rbx)
;
; INSTRUCTION SUMMARY:
; mov - Move/copy data between registers and memory
; cmp - Compare two values (sets flags for conditional jumps)
; je  - Jump if equal (used after cmp)
; jl  - Jump if less than (used after cmp)
; jg  - Jump if greater than (used after cmp)  
; jge - Jump if greater than or equal (used after cmp)
; jne - Jump if not equal (used after cmp)
; inc - Increment by 1
; dec - Decrement by 1
; add - Add two values
; push/pop - Save/restore values on stack
; call - Call a function
; ret - Return from function
; syscall - Make system call to kernel
;===============================================================================