Load relevant file context before starting a task: $ARGUMENTS

Parse $ARGUMENTS to identify the task type and subject. Then read the relevant files listed below so you are fully informed before making any changes.

The point of this command is discipline, not the specific list: **before touching code, read the file that owns the behavior, its direct callers, and its tests.** Adapt the routing table below to your own project structure.

<!-- TODO(kit): replace the task-type routes below with your project's real modules and file layout. Keep the shape: for each task type, list the 2-4 files that must be read first. -->

---

## Task type routing

Identify which task type best matches $ARGUMENTS and follow the corresponding file list:

### `add-feature [name] [area]`
Read:
- `src/lib/[area].ts` — existing logic in the same area, for pattern/consistency reference
- `src/data/[area].ts` (or config) — confirm any IDs/keys you depend on exist
- `src/[area]/index.ts` — understand how entries are registered/wired

### `add-data [name]`
Read:
- `src/data/*.ts` — existing entries of the same type for shape/balance reference
- The validator (if any) that checks this data type
- The type/interface file that defines the entry's shape

### `store [feature or field name]`
Read:
- `src/store/*.ts` — search for the relevant state field or method
- `src/types/*.ts` — current type shape for that slice of state

### `balance / tune [area]`
Read:
- The data file holding the tunable values
- The calculation module that consumes them
- Any reference/design doc that documents the intended curve

### `fix [component or area]`
Read the file most likely to contain the bug. If unsure:
- UI bug → read the named component in `src/components/`
- Logic/calculation bug → read the relevant module in `src/lib/`
- State/persistence bug → read `src/store/` around the affected method
- Display ↔ calculation mismatch → read BOTH the compute module and the display module (a common bug class is the two drifting apart)

### `core [subsystem name]`
Read:
- `src/core/` — the shared pipeline/engine module and its ordering rules
- The display/consumer that reads the pipeline's output
- The type file defining the pipeline's data shapes

---

## After reading the files

Summarise what you found:
1. **What already exists** — relevant patterns, existing items of the same type, baseline values
2. **What needs to be added/changed** — specific files and fields
3. **Any gotchas** — missing dependencies, version bumps needed, systems that auto-track vs manual registration
4. **Ready to proceed** — confirm with the user before making changes, unless the task is clearly defined
