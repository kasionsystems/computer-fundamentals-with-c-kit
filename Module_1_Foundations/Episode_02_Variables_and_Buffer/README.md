# Episode 2: Variables, Data Types & Buffer Discipline
**Concept (1 Hr):** Data types and their sizes (`sizeof`), characters as numbers, `float` vs `double`, constants (`const`, `#define`), assignment, and how `scanf` reads the input buffer.

## Drill 1: Variable Swap with Temp
- **Problem Statement:** Read two integers A and B. Swap their values using a third temporary variable and print them separated by a single space.
- **Hidden Traps:** Both numbers equal to `0`, or identical negative integers.

## Drill 2: Mixed Type Student Record
- **Problem Statement:** Read an integer Roll Number, a double CPI, and a character Section code. Print them as `Roll: <roll> | CPI: <cpi to 2 decimals> | Sec: <sec>`.
- **Hidden Traps:** Reading `%c` right after numeric input captures leftover `\n` unless formatted as `scanf(" %c", &sec)`.

## Homework (required, before Episode 3): checked with check.sh
Statements are in the Episode 2 PDF, Practise section.

| PDF problem | Test file |
|---|---|
| CP1 Character codes | `ep02_cp1_tests.txt` |
| CP2 Rotate three | `ep02_cp2_tests.txt` |
| CP3 Shop bill | `ep02_cp3_tests.txt` |
| CP4 Exchange grades | `ep02_cp4_tests.txt` |

P1–P5 (predict and debug) are pen-and-paper. Solutions to P1–P5 and CP1–CP4 are in the separate `Episode-2_Solutions.pdf`: open it only after you have attempted every problem.
