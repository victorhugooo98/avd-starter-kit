Run the full pre-commit verification checklist for YourApp.

Execute these steps in order and report results:

1. **Lint** — Run `npm run lint`
   - Fix all ESLint errors and warnings before continuing

2. **Type check** — Run `npx tsc --noEmit`
   - Fix all TypeScript errors before continuing

3. **Unit tests** — Run `npm run test`
   - All tests must pass. If any fail, identify root cause and fix.

4. **Manual verification reminders** (remind the user to verify in the running app):
   - [ ] The feature's primary flow works end-to-end
   - [ ] State updates correctly after the action
   - [ ] Any dependent/derived values update correctly
   - [ ] State persists across a reload (if persistence is involved)
   - [ ] If persisted state was modified: existing persisted state loads without errors

<!-- TODO(kit): tailor the manual-verification list to your app's real critical flows. -->

Report any failures clearly with the error message and suggested fix.

5. **Data integrity gate** — did this change add or rename any data/config entries (IDs, keys, enum values)?
   - Yes → run the project-specific validators (if any) and confirm they pass
   - No → skip

6. **Adversarial gate** — decide before proceeding to `/release`:
   - Is this a logic-heavy change (new library function, store method, core-pipeline change, formula, or anything in `src/lib/` or the store)?
     → Run `/adversarial-review [feature-name]` now before committing.
   - Is this a pure data addition (new config entry with no new logic)?
     → Adversarial review is optional. Skip if the validators passed cleanly and types compile.

   Rule of thumb: if you wrote or modified any function in `src/lib/` or any method in the store, run `/adversarial-review` before pushing.
