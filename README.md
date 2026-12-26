# wait-your-turn

Several people, AI coding sessions or scripts can share one Windows PC without overloading it. You put `build.sh`, `gpu.sh` or `quiet.sh` in front of a command, and it waits for its turn:

- **Builds** run one at a time, and two while enough memory is free. They run at low priority and use half of the processors with Cargo and CMake, so the PC stays usable.
- **GPU programs** run one at a time.
- **Timings** run alone, with no other build or GPU program from the queue beside them.

You can always see who runs, who waits and what ran before. There is no server and nothing to install: the queue is a few Bash scripts and a folder of small files.

## What it doesn't do

- It only knows about commands that are started through it. A build or game that is started directly doesn't wait, and nobody waits for it.
- It doesn't limit the memory or the graphics memory of a job.
- It is for one PC, not for several over a network.

It is made for **Windows with Git Bash**, and has only been tested with small commands on one Windows PC. It hasn't been tried on Linux or macOS, and parts of it need Windows.

## Quick start

You need [Git for Windows](https://git-scm.com/download/win), which includes Git Bash. In Git Bash:

```bash
git clone https://github.com/Tuafo/wait-your-turn.git /c/wait-your-turn
```

Any other folder on a local disk works too. **Everybody on the PC must use the same folder.** A second copy is a second line, and the two know nothing of each other.

Then go to your project and start your commands through the queue. `ann` is any short name without spaces; others see it in the line.

```bash
Q=/c/wait-your-turn

# a build
bash $Q/build.sh ann cargo build --release
bash $Q/build.sh ann cmake --build build

# a program that uses the graphics card
bash $Q/gpu.sh ann ./my_program.exe

# a timing, alone on the PC
bash $Q/quiet.sh ann bash $Q/gpu.sh ann ./my_program.exe
```

From PowerShell:

```powershell
& "C:\Program Files\Git\bin\bash.exe" -lc 'cd /c/path/to/project && bash /c/wait-your-turn/build.sh ann cargo build --release'
```

The exit code of your command is passed on.

## With an AI coding agent

[`skills/wait-your-turn/SKILL.md`](skills/wait-your-turn/SKILL.md) teaches an agent when and how to use the queue. For Claude Code, copy its folder into your skills folder:

```bash
mkdir -p ~/.claude/skills
cp -r /c/wait-your-turn/skills/wait-your-turn ~/.claude/skills/
```

It expects the queue in `C:\wait-your-turn`. If yours is somewhere else, set the environment variable `WAIT_YOUR_TURN_DIR` to that folder, written like `/d/tools/wait-your-turn`.

For other agents, put the text of that file into their instructions. To have it used every time, add a line such as "Start every build and GPU run through the wait-your-turn skill" to your `CLAUDE.md` or `AGENTS.md`.

## Rules

- **Order:** `quiet.sh` outside, `gpu.sh` inside. Never `build.sh` inside `quiet.sh`, which waits forever, and never a build inside `gpu.sh`.
- Keep `quiet.sh` to minutes. Everyone waits for it.
- For a timing on the graphics card use both, `quiet.sh` and `gpu.sh`. With `gpu.sh` alone, builds may run beside it.
- `quiet.sh` prints a `[quiet]` line at the start and at the end. If it says `NOT QUIET`, a compiler or a program from your builds folder worked beside it without the queue, and that timing doesn't count. It doesn't name other programs, such as a browser: look at the CPU load in the same line.
- Don't stop somebody else's job to get ahead.

## Who runs, who waits

```bash
cat $Q/*.lock/owner                       # running: build, build2 and gpu
head $Q/queue-build/* $Q/queue-gpu/*      # waiting, the first file is the next one
tail $Q/history.log                       # who took and left a place, and when
```

"No such file" means that nobody is there. `[measure]` is a timing: it has a ticket in both queues, and while it runs it holds all three places. `[passed]` is a job that went ahead of a waiting timing.

## Settings

They are in [`settings.sh`](settings.sh), and nothing has to be changed. Each can also be set as an environment variable before a command.

| Setting | What it does | Without a change |
|---|---|---|
| `QUEUE_SECOND_BUILD_GB` | free memory a second build needs, in GB | 24, so a PC with less memory always runs one build |
| `QUEUE_BUILD_JOBS` | jobs of one Cargo or `cmake --build` build; other tools need their own option, such as `make -j4` | half of the processors |
| `QUEUE_BUILDS_FOLDER` | `quiet.sh` reports programs from this folder that run beside a timing | `CARGO_TARGET_DIR` if it is set, otherwise the git checkout you are in |
| `QUEUE_COMPILERS` | compilers and build tools that `quiet.sh` reports from any folder | common C, C++ and Rust ones |

If you have several checkouts, set `QUEUE_BUILDS_FOLDER` to the folder that holds them all, for example `'C:\dev'`.

## How the order is decided

First come, first served, by the time the command was started. There are no priority numbers.

The one exception is a **waiting timing**. It holds nothing until everything is free, so others may use the time:

| Who may go ahead of a waiting timing | When |
|---|---|
| A build | during the timing's first 10 minutes of waiting |
| A build | while another build has already run for over 10 minutes, until the timing has waited 2 hours |
| A build | while one GPU job has run for over 10 minutes |
| A GPU run | while a build is running, during the timing's first hour of waiting |

Otherwise nothing new starts: the running jobs finish, then the timing runs.

If your own waiting job stopped and you start it again, it can keep its old place. The time is in its file in `queue-build` or `queue-gpu`:

```bash
LOCK_SINCE="2026-01-31 13:10:45" bash $Q/build.sh ann <command>
```

Use it only for a job that really waited since then.

## When something crashed

**Usually there is nothing to do.** Don't delete files by hand.

- A job that ends normally, fails or gets Ctrl+C gives its place back at once.
- A killed job stops refreshing its place. After 3 minutes the next one takes it over.
- The ticket of a killed job that was still waiting counts for 1 minute more, then it is removed.

If you kill the script, the program it started may still be running. Close that program yourself, or it works beside the next job.

If a place seems stuck, see when it was last refreshed. A time within the last minute means that the job is alive, only slow:

```bash
date +%T; ls -l --time-style=+%T $Q/*.lock/beat
```

## Licence

[MIT](LICENSE)
