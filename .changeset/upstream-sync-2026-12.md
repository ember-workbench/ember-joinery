---
'@ember-joinery/primitives': patch
'@ember-joinery/ember': patch
---

Sync with upstream: shadcn-ui/ui b37b8de and ember-primitives b054fa9.

- The style sheets take shadcn's new rules. An input group does not show the focus or error ring of a control in a popover inside it.
- A disabled menu link item (`LinkItem @disabled`) does not follow its link.
- The command hotkey ignores a `keydown` event with no `key`, such as the event that autofill sends.
- A rating's range input goes back to the shown value when the value does not change.
- The default summary of a display-only rating counts up to `@max` when `@step` is less than 1.
