# Cursor note-to-self: quality code

Notes for future code generation to reduce foreseeable mistakes and bugs. Update this file when new patterns or lessons are learned.

---

## API constraints and type conformances

**Issue:** Code used a type with an API that has protocol constraints (e.g. generic `where` requirements), but the type did not conform to the required protocol, causing compile errors (e.g. “requires that X conform to Hashable”).

**Example:** `navigationDestination(item: $selectedLesson)` requires the item type to be `Hashable`. `LessonDestination` was only `Identifiable`, so the compiler reported the error until `Hashable` was added.

**Prevention when writing code:**

1. **Check the API when using it.** For any API that takes a generic type (SwiftUI modifiers, initializers, functions), check what protocols that type must conform to (signature, docs, or error tooltip).
2. **Satisfy the constraint in the same change.** When you introduce or use a type with such an API, add the required protocol conformance to that type in the same edit (e.g. add `Hashable` to the struct).
3. **Treat “item” types as part of the contract.** For APIs that take an “item” or “value” type (e.g. navigation by item, list selection), the item type is part of the API contract; add required conformances when you first use it with that API.
4. **Build after adding usage.** Compiling right after adding the call surfaces missing conformances immediately so they can be fixed in the same pass.

**Rule of thumb:** When using a type with a constrained API, ensure the type satisfies the constraint in the same change.

---

## Swift struct: new property vs. custom init

**Issue:** A new stored property was added to a Swift struct and used at the call site, but the struct had a **custom `init`** that did not include that property. The compiler reported “Extra argument 'X' in call” at the caller, not in the struct file.

**What happened:** In `ExerciseView`, we added `var onBackToHome: () -> Void = {}` and had `AudioLessonView` call `ExerciseView(..., onBackToHome: onBackToHome)`. `ExerciseView` also had an explicit `init(lessonIndex:group:dayInWeek:)` that only took three parameters and did loading/setup. In Swift, a custom `init` **replaces** the synthesized memberwise initializer, so the only valid initializer was the three-parameter one. The fourth argument `onBackToHome` was therefore “extra” and the build failed.

**Why Cursor missed it:** The property was added and the call site was updated in the same logical change, but no one checked whether the **same struct** already defined an `init(...)`. The mismatch (property and call included `onBackToHome`, init did not) was foreseeable: any time a struct has both a new property and a custom init, the init must be updated or the call will fail.

**Prevention when writing code:**

1. **When adding a new stored property to a Swift struct**, immediately search that same file for `init(` (or `init (`). If a custom initializer exists, add the new parameter to that init (with a default if desired) and assign it (e.g. `self.onBackToHome = onBackToHome`) in the same edit.
2. **Same-change rule:** Adding a property that will be passed from a caller counts as “adding a property.” Update the custom init in the same pass so the call site stays valid.
3. **Rule of thumb:** New stored property on a struct → grep for `init` in that file → update init to include and assign the new property.

---

*Add new sections below as new lessons are learned.*
