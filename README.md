# Cyber Vault – Code Breaker Game (Assembly Language Project)

A 32-bit x86 Assembly Language (MASM + Irvine32) text-based code-breaking game inspired by Mastermind and Bulls & Cows.

## Overview

The computer generates a secret **4-digit code** using unique digits from `1` to `6`. The player has **8 attempts** to crack the code. After each valid guess, the game reports:
- **Exact matches**: correct digits in the correct position
- **Misplaced matches**: correct digits in the wrong position

## Architecture & Procedures

The core game logic is implemented through five user-defined MASM procedures:
1. `GenerateCode` – Generates a 4-digit secret code (`1`–`6`) with no repeated digits.
2. `ValidateGuess` – Ensures the player's input is a valid 4-digit number with unique digits from `1` to `6`.
3. `CheckExactMatches` – Counts digits matching both value and position.
4. `CheckMisplacedDigits` – Counts digits present in the secret code at different positions.
5. `CheckGameStatus` – Determines win (`1`), loss (`2`), or continue (`0`).

## Tech Stack

- **Language**: 32-bit x86 Assembly (MASM)
- **Library**: Irvine32 (`ReadInt`, `WriteString`, `WriteDec`, `Randomize`, `RandomRange`, `Clrscr`, `Crlf`)
- **IDE**: Visual Studio

## Files

- [`cyber_vault.asm`](cyber_vault.asm) – Complete MASM source code
- [`Cyber_Vault_COAL_Final_Project_Report.docx`](Cyber_Vault_COAL_Final_Project_Report.docx) – Full COAL Lab Final Project Report
