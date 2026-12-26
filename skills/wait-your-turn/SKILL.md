---
name: wait-your-turn
description: Run slow builds, GPU programs and timings through the shared queue on this PC, so that several people, AI sessions and scripts don't overload it. Use before starting any compile, large test build, game, renderer, GPU test, benchmark or profiling run, and when asked who is running or waiting.
---

# Wait your turn: the queue on this PC

Other sessions and people share this PC. Start every slow build, GPU program and timing through the queue. It waits for its turn, runs the command and passes on its exit code.

The queue is the folder in `WAIT_YOUR_TURN_DIR`, or `C:\wait-your-turn` if that isn't set. In Git Bash:

```bash
Q=${WAIT_YOUR_TURN_DIR:-/c/wait-your-turn}
```

If `$Q/build.sh` doesn't exist, ask the user where the queue is. Never make a second copy: it would be a separate line.

## Which script

`<who>` is a short name without spaces for this session or task. Others see it in the line.

| The command | Start it with |
|---|---|
| compiles, or builds tests | `bash $Q/build.sh <who> <command>` |
| uses the graphics card | `bash $Q/gpu.sh <who> <command>` |
| is a timing on the graphics card | `bash $Q/quiet.sh <who> bash $Q/gpu.sh <who> <command>` |
| is a timing without the graphics card | `bash $Q/quiet.sh <who> <command>` |

Quick commands (git, formatters, reading files) don't need the queue.

- Build first, as its own command, then run the program. A command that compiles and then runs on the GPU should be split in two.
- `quiet.sh` goes outside, `gpu.sh` inside. **Never `build.sh` inside `quiet.sh`: it waits forever.** Never a build inside `gpu.sh`.
- Keep `quiet.sh` to minutes. Everyone waits for it.
- Start the command as a background task. Waiting can take longer than the time limit of one command.
- Waiting is normal. Don't start the command again, and don't run it without the queue because the line is long.
- If a `[quiet]` line says `NOT QUIET`, the timing doesn't count. Say so, and run it again.

## Who runs, who waits

```bash
cat $Q/*.lock/owner                    # running: build, build2, gpu
head $Q/queue-build/* $Q/queue-gpu/*   # waiting, the first file is the next one
tail $Q/history.log                    # who took and left a place, and when
```

"No such file" means that nobody is there. `[measure]` is a timing.

## Never

- Never delete, move or edit `.lock` folders, tickets or `history.log`. A killed job's place is taken over by itself after about 3 minutes.
- Never stop a job that isn't yours, even if it looks stuck. Tell the user who holds the place and since when.
- If you stop your own job, check that the program it started has ended too.
