# Episode 1: Computing Basics, Structure of C & Standard I/O
**Concept (1 Hr):** Algorithms, flowcharts, stored-program concept, compiler workflow, `main()`, `printf`/`scanf`.

## Drill 1: Formatted Personal Profile
- **Problem Statement:** Print a student's Name (`Aarav Sharma`), Roll Number (`260101`), and Department (`CSE`) across three separate lines.
- **Hidden Traps:** Trailing spaces at the end of lines or missing final newline characters (`\n`).

## Drill 2: Basic Arithmetic Engine
- **Problem Statement:** Read two integers A and B. Compute and print `A + B`, `A - B`, and `A * B` separated by single spaces.
- **Hidden Traps:** Zero inputs, negative integers (e.g., `-5 -10`), and large integers where `A * B` would overflow a 32-bit `int`. Signed overflow is **undefined behaviour**, so choose `long long` *before* calculating. Run `./check.sh --asan` once to see the sanitizer report it.

## Homework (required, before Episode 2): checked with check.sh
Statements are in the Episode 1 PDF, Practise section.

| PDF problem | Test file |
|---|---|
| CP1 Square and cube | `ep01_cp1_tests.txt` |
| CP2 Three-number report | `ep01_cp2_tests.txt` |
| CP3 Seconds to h-m-s | `ep01_cp3_tests.txt` |
| CP4 Big sum, bigger product | `ep01_cp4_tests.txt` |

P1–P5 (predict and debug) are pen-and-paper. Solutions to P1–P5 and CP1–CP4 are in the separate `Episode-1_Solutions.pdf`: open it only after you have attempted every problem.
