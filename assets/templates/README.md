# How to add a letter

1. Copy an existing file in this folder (e.g. `leave_sick_student.json`) and rename it, e.g. `leave_urgent_work.json`.
2. Change `"id"` inside the file to the same name: `"leave_urgent_work"`.
3. Add the id to the right category's `"letters"` list in `index.json`.
4. Optional: add the id to `"popular"` at the top of `index.json` to show it in "Popular letters" on the home screen.
5. Run `flutter test`. It checks every template and tells you exactly what is wrong.

## Fields (the form)

| key        | meaning |
|------------|---------|
| `key`      | Name used in the letter as `{key}` |
| `type`     | `text`, `multiline`, `number`, `phone`, `cnic`, `date`, `dropdown` |
| `label`    | `{"en": "...", "ur": "..."}` shown above the box |
| `hint`     | Optional example text shown inside the empty box |
| `required` | `false` for optional boxes (default is required) |
| `profile`  | Auto-fill from saved details: `name`, `father_name`, `cnic`, `phone`, `address`, `city` |
| `options`  | For dropdowns: `value`, `label` (shown in the form), `text` (written in the letter; defaults to `label`) |
| `default`  | Dropdown value chosen at start |

## Letter blocks

`"letter": {"en": [...], "ur": [...]}`: a list of blocks, drawn top to bottom.

| type        | looks like |
|-------------|-----------|
| `text`      | Lines exactly as written (address, salutation, closing). `"align": "center"` is allowed |
| `paragraph` | Justified body paragraph |
| `subject`   | Bold line |
| `heading`   | Big, centered, underlined (AFFIDAVIT) |
| `numbered`  | `"items": [...]`, numbered automatically (1. / 1۔) |
| `signature` | Bold, pushed to the end side (deponent) |
| `note`      | Small text in a box (stamp-paper note) |

## Placeholders

- `{name}`: what the user typed. Dates are written as "20 November 2026" / "20 نومبر 2026".
- `{today}`: today's date.
- `{gender:boy=کا طالب علم|girl=کی طالبہ}`: picks text using a dropdown's value. `*` means "any other value".
- If an **optional** field is left empty, every line that uses it is removed automatically.
