# Flaky Command Debugger

A bash tool for debugging commands that fail rarely and intermittently.
It repeatedly runs a target script, capturing its stdout and stderr on
every attempt, and stops as soon as the command fails — printing the
captured output along with the number of runs it took to reproduce
the failure.

## Why

Some bugs only show up occasionally — a race condition, a random seed
hitting an edge case, a flaky network call. Manually re-running a
command dozens or hundreds of times to catch one in the act is
tedious. This tool automates that loop.

## Features

- Runs a target script repeatedly until it exits with a non-zero status
- Captures stdout and stderr to separate log files on each run
- Reports exactly how many runs it took to trigger the failure
- Prints the captured output from the failing run at the end

## Usage

```bash
./run_until_fail.sh
```

By default it runs `flaky.sh` in the same directory. Edit the script
to point at a different command if needed.

**Example output:**

```
Failed after 37 runs
----- STDERR -----
----- STDOUT -----
Something went wrong
```

## Files

- `run_until_fail.sh` — the wrapper that loops, captures output, and reports results
- `flaky.sh` — example flaky script used for testing (fails roughly 1 in 100 runs)

## Requirements

- Bash
- Linux (tested on Ubuntu)

## License

MIT