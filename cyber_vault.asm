INCLUDE Irvine32.inc

MAX_ATTEMPTS = 8

.data
    titleMsg        BYTE "CYBER VAULT - CODE BREAKER GAME",0
    rulesMsg        BYTE "Guess the secret 4-digit code.",0
    rulesMsg2       BYTE "Digits must be 1 to 6, with no repetition.",0
    rulesMsg3       BYTE "You have 8 attempts to crack the code.",0
    guessPrompt     BYTE "Enter your 4-digit guess: ",0
    invalidMsg      BYTE "Invalid guess! Use 4 different digits from 1 to 6.",0
    exactMsg        BYTE "Exact matches: ",0
    misplacedMsg    BYTE "Misplaced matches: ",0
    attemptsMsg     BYTE "Attempts remaining: ",0
    winMsg          BYTE "Congratulations! You cracked the code!",0
    loseMsg         BYTE "Game over! You could not crack the code.",0
    secretMsg       BYTE "The secret code was: ",0

    secret          BYTE 4 DUP(0)
    guess           BYTE 4 DUP(0)
    exactCount      DWORD 0
    misplacedCount  DWORD 0
    attemptsLeft    DWORD MAX_ATTEMPTS

.code
main PROC
    call Clrscr

    mov edx, OFFSET titleMsg
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET rulesMsg
    call WriteString
    call Crlf
    mov edx, OFFSET rulesMsg2
    call WriteString
    call Crlf
    mov edx, OFFSET rulesMsg3
    call WriteString
    call Crlf
    call Crlf

    call Randomize
    call GenerateCode

gameLoop:
    cmp attemptsLeft, 0
    je gameLost

    mov edx, OFFSET guessPrompt
    call WriteString
    call ReadInt
    call ValidateGuess
    cmp eax, 1
    jne invalidGuess

    dec attemptsLeft
    call CheckExactMatches
    call CheckMisplacedDigits

    mov edx, OFFSET exactMsg
    call WriteString
    mov eax, exactCount
    call WriteDec
    call Crlf

    mov edx, OFFSET misplacedMsg
    call WriteString
    mov eax, misplacedCount
    call WriteDec
    call Crlf

    mov edx, OFFSET attemptsMsg
    call WriteString
    mov eax, attemptsLeft
    call WriteDec
    call Crlf
    call Crlf

    call CheckGameStatus
    cmp eax, 1
    je gameWon
    cmp eax, 2
    je gameLost
    jmp gameLoop

invalidGuess:
    mov edx, OFFSET invalidMsg
    call WriteString
    call Crlf
    jmp gameLoop

gameWon:
    mov edx, OFFSET winMsg
    call WriteString
    call Crlf
    jmp finishGame

gameLost:
    mov edx, OFFSET loseMsg
    call WriteString
    call Crlf
    mov edx, OFFSET secretMsg
    call WriteString
    mov esi, 0
showSecret:
    cmp esi, 4
    je finishGame
    movzx eax, BYTE PTR secret[esi]
    call WriteDec
    inc esi
    jmp showSecret

finishGame:
    call Crlf
    exit
main ENDP

; 1. GenerateCode: generates four different digits from 1 to 6
GenerateCode PROC
    push ebx
    push esi
    push edi
    mov esi, 0
generateLoop:
    mov eax, 6
    call RandomRange
    inc eax
    mov bl, al
    mov edi, 0
checkDuplicate:
    cmp edi, esi
    jae saveDigit
    cmp bl, secret[edi]
    je generateLoop
    inc edi
    jmp checkDuplicate
saveDigit:
    mov secret[esi], bl
    inc esi
    cmp esi, 4
    jb generateLoop
    pop edi
    pop esi
    pop ebx
    ret
GenerateCode ENDP

; 2. ValidateGuess: EAX input; returns 1 if valid, otherwise 0
ValidateGuess PROC
    push ebx
    push ecx
    push edx
    push esi
    push edi

    cmp eax, 1000
    jb invalidInput
    cmp eax, 9999
    ja invalidInput

    mov ebx, 10
    mov esi, 3
    mov ecx, 4
extractDigits:
    xor edx, edx
    div ebx
    cmp edx, 1
    jb invalidInput
    cmp edx, 6
    ja invalidInput
    mov guess[esi], dl
    mov edi, esi
    inc edi
checkGuessDuplicate:
    cmp edi, 4
    jae nextDigit
    cmp dl, guess[edi]
    je invalidInput
    inc edi
    jmp checkGuessDuplicate
nextDigit:
    dec esi
    loop extractDigits

    cmp eax, 0
    jne invalidInput
    mov eax, 1
    jmp validateEnd

invalidInput:
    mov eax, 0

validateEnd:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
ValidateGuess ENDP

; 3. CheckExactMatches: counts digits in correct positions
CheckExactMatches PROC
    push esi
    mov exactCount, 0
    mov esi, 0
exactLoop:
    cmp esi, 4
    jae exactEnd
    mov al, guess[esi]
    cmp al, secret[esi]
    jne nextExact
    inc exactCount
nextExact:
    inc esi
    jmp exactLoop
exactEnd:
    pop esi
    ret
CheckExactMatches ENDP

; 4. CheckMisplacedDigits: counts correct digits in wrong positions
CheckMisplacedDigits PROC
    push ebx
    push esi
    push edi
    mov misplacedCount, 0
    mov esi, 0
outerLoop:
    cmp esi, 4
    jae misplacedEnd
    mov bl, guess[esi]
    cmp bl, secret[esi]
    je nextOuter
    mov edi, 0
innerLoop:
    cmp edi, 4
    jae nextOuter
    cmp bl, secret[edi]
    je foundDigit
    inc edi
    jmp innerLoop
foundDigit:
    inc misplacedCount
nextOuter:
    inc esi
    jmp outerLoop
misplacedEnd:
    pop edi
    pop esi
    pop ebx
    ret
CheckMisplacedDigits ENDP

; 5. CheckGameStatus: EAX = 1 win, 2 lose, 0 continue
CheckGameStatus PROC
    mov eax, 0
    cmp exactCount, 4
    je playerWon
    cmp attemptsLeft, 0
    je playerLost
    ret
playerWon:
    mov eax, 1
    ret
playerLost:
    mov eax, 2
    ret
CheckGameStatus ENDP

END main
