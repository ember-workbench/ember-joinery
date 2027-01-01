---
'@ember-joinery/ember': patch
'@ember-joinery/tiptap': patch
---

The rail of the `Sidebar` has `type="button"`. In a `<form>`, a click on the rail no longer sends the
form. The document of the `RichTextEditor` has `role="textbox"` before the editor starts, so a page
from the server has the role too.
