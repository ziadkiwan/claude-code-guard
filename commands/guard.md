Review checkpoint guard. Argument: $ARGUMENTS

- `off` → write `off` to `.claude/review-threshold`
- `on` → delete `.claude/review-threshold` (reverts to default 50)
- a number (e.g. `20`) → write that number to `.claude/review-threshold`
- empty/no argument → read `.claude/review-threshold` and report status: off, custom threshold, or default (50)

Confirm briefly.