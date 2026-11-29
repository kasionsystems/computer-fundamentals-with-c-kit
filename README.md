# Computer Fundamentals with C: Drill Kit

The practice kit for the **Computer Fundamentals with C** course by **KasiOnSystems**: [course site](https://kasionsystems.github.io/computer-fundamentals-with-c/) · [youtube.com/@kasionsystems](https://www.youtube.com/@kasionsystems).
Each episode has a README with the problems, plus test files. You check your code with `check.sh`, our checker program.

> Independent course material. Not affiliated with or endorsed by any university or institution.

## 1. Set up (once)
This course expects **Linux** with the **gcc** compiler.
- **Linux** (for example Ubuntu): run `gcc --version`. If it is missing: `sudo apt update && sudo apt install build-essential`.
- **Windows**: install **WSL**. In PowerShell as administrator, run `wsl --install`, restart, then work in the "Ubuntu" app.
- **macOS** also works: run `xcode-select --install`. On a Mac, `gcc` runs Apple's clang.

Then get the kit:
```bash
git clone https://github.com/kasionsystems/computer-fundamentals-with-c-kit
cd computer-fundamentals-with-c-kit
```
Or use **Code → Download ZIP** on this page. If you downloaded the ZIP, run `chmod +x check.sh` once.

## 2. Check your code
```bash
./check.sh my_drill1.c Module_1_Foundations/Episode_01_Basics_and_IO/ep01_drill1_tests.txt
```
- **Step 1, compile:** the checker compiles with `gcc -Wall -Wextra -Werror`, so any warning counts as a failure.
- **Step 2, run:** it runs your program on every test in the file.
- **Step 3, compare:** it compares your output with the expected output, character by character. This works like the online judges used in coding contests and interviews: if even one character is different (an extra space, a missing new line), the test fails. The checker shows exactly where.

Options:
| Option | What it does |
|---|---|
| `-linux` / `-mac` | Choose the system yourself (leave it out and the checker detects it) |
| `--asan` | Also catch memory bugs and undefined behaviour while your program runs (required from Episode 9, arrays, onwards; useful from Episode 1) |
| `--lenient` | Ignore trailing spaces and a missing final new line (strict is the default; keep it strict) |

## 3. How to work through an episode
Use the same 5 steps on every problem:
1. Read the problem twice: input, output, exact format.
2. List the edge cases on paper: zero, negative numbers, the largest values.
3. Write the code.
4. Compile with the strict flags.
5. Run the checker on every test.

A drill is **mastered** when it passes every test, and the next day you can rewrite it from a blank file in 15 minutes or less and it passes first time.
The test files show every test. Try to list the edge cases yourself **before** you open them; that is the skill this kit trains.

## 4. Episodes
The course has 15 episodes in 3 modules. Each episode here matches the YouTube video and PDF with the same number. New episodes are added here as they are released.

| Module | Episode | Topic |
|---|---|---|
| 1 · Foundations | 1 | [Computing Basics, Structure of C & Standard I/O](Module_1_Foundations/Episode_01_Basics_and_IO/README.md) |
| 1 · Foundations | 2 | [Variables, Data Types & Buffer Discipline](Module_1_Foundations/Episode_02_Variables_and_Buffer/README.md) |

## Test file format
```
IN:
10 4
OUT:
14 6 40
END
```
Lines between `IN:` and `OUT:` are typed into your program. Lines between `OUT:` and `END` are the exact expected output.

## Found a mistake?
Please open an issue on GitHub. Contributions (pull requests) are not accepted for now.

---
© 2026 KasiOnSystems. All rights reserved. You may download, clone and run this kit for your own learning. Sharing links is welcome; copying, republishing or commercial use requires written permission. Independent material, not affiliated with or endorsed by any institution. See [LICENSE](LICENSE).
