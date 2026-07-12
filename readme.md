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

## Testing your own script

You can point this tool at any command of your own — not just the
included `flaky.sh` example.

1. **Make sure your script is executable:**

```bash
   chmod +x your_script.sh
```

2. **Edit `run_until_fail.sh`** and change the line that calls `flaky.sh`
   to call your script instead:

```bash
   ./your_script.sh > stdout.log 2> stderr.log
```

3. **Run the wrapper:**

```bash
   ./run_until_fail.sh
```

4. The wrapper will keep running your script in a loop until it exits
   with a non-zero status (i.e. fails), then print:
   - How many runs it took to fail
   - Everything captured on stdout
   - Everything captured on stderr

### Notes

- Your script must actually **exit with a non-zero status on failure**
  (e.g. `exit 1`) for the wrapper to detect it. A script that just
  prints an error but exits `0` will look like a success to the loop.
- If your script is slow, the loop could take a while to reproduce a
  rare failure — consider adding a progress message (e.g. print the
  run count every 50 iterations) if you're testing something
  long-running.
- Log files (`stdout.log`, `stderr.log`) get overwritten on every run,
  so only the failing run's output is kept at the end — you don't need
  to clean them up between attempts.

## About stdout.log and stderr.log

The wrapper captures two separate output streams from the target script:

- **`stdout.log`** — normal program output (e.g. `echo "some message"`)
- **`stderr.log`** — error output (only messages explicitly sent there
  with `>&2`, or written by tools that report errors on stderr by
  convention)

### Why stderr.log may be empty

Whether `stderr.log` ends up with anything in it depends entirely on
**how the target script writes its output** — not on whether it
succeeded or failed.

For example, the included `flaky.sh` writes both its success and
failure messages using a plain `echo`:

```bash
echo "Something went wrong"
exit 1
```

Plain `echo` always writes to stdout by default. `exit 1` sets the
script's *exit status* to failure, but it does not redirect the text
itself — those are two independent things. So even on a failing run,
`stdout.log` will contain `"Something went wrong"`, and `stderr.log`
will stay empty, because nothing was ever explicitly sent there.

If you want a script to report errors on stderr (which is generally
considered good practice), it needs to redirect that specific line:

```bash
echo "Something went wrong" >&2
```

**In short:** an empty `stderr.log` doesn't mean the capture is
broken — it means the script itself never wrote anything to stderr.
The wrapper is only responsible for capturing whatever each stream
actually receives.

## License

MIT
