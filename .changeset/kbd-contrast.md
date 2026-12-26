---
'@ember-joinery/ember': patch
---

Kbd's keys meet WCAG AA. A key's text is `--muted-foreground` with a fifth of `--foreground` in it. This gives 4.5:1 or more on `--muted` in every base colour, light and dark. Upstream's colour gave 3.9:1 to 4.5:1 in the light themes. A key in a tooltip keeps the tooltip's colours. If your app has its own rule that darkens the keys, you can remove it.
