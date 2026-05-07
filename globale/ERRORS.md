# Recurring errors — [PROJECT NAME]
> ALWAYS read before starting a task.
> Updated: [DATE]

---

## Architectural errors
> Wrong decisions already made and corrected
- ❌ [error] → ✅ [correct solution]

---

## Pattern errors
> Wrong uses of frameworks or libraries
- ❌ [e.g. using DB::table() instead of Eloquent] → ✅ [use Model with cast]
- ❌ [e.g. logic in Controller] → ✅ [logic in Service]

---

## Dangerous files
> Files that look simple but hide critical dependencies
| File | Why dangerous | How to touch it |
|------|---------------|-----------------|
| `[path]` | [reason] | [safe procedure] |

---

## Mandatory sequences
> Some operations must be done in precise order
- For [operation]: first [A] then [B] then [C]

---

## Never do
- Never modify existing migrations — always create a new migration
- Never change API response structure without updating frontend
- [project-specific rule]
