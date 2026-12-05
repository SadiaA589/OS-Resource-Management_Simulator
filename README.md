# OS Resource Management and Virtual Memory Simulator (Bash)

An interactive, menu-driven Bash simulator for core Operating System concepts.

## Features
- Banker's Algorithm (deadlock avoidance, safe sequence)
- Page Replacement: FIFO, LRU, Optimal (hits, faults, ratios)
- Memory Allocation: First Fit, Best Fit, Worst Fit

## How to run
```bash
bash os_simulator.sh
```
Requires only Bash and `awk` (available on any Linux/Unix/WSL/Git Bash).

## Sample inputs used in the report
- Banker's: 5 processes, 3 resources, Total = 10 5 7
- Page replacement: `7 0 1 2 0 3 0 4 2 3 0 3`, 3 frames
- Memory: blocks `100 500 200 300 600`, processes `212 417 112 426`

## Results
| Algorithm | Hits | Faults |
|---|---|---|
| FIFO | 2 | 10 |
| LRU | 3 | 9 |
| Optimal | 5 | 7 |

## Folder structure
- `os_simulator.sh` source code
- `screenshots/` program output
- `report/` project report (PDF/Word)
- `slides/` presentation

Author: Sadia Afrin Kona | ID: 20255103063 | Course: Operating System Lab
