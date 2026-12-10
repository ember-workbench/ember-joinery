---
'@ember-joinery/ember': minor
'@ember-joinery/formwright': minor
---

New: Joinery's CSS sets out Formwright's `f.List` (`@ember-formwright/ember` 4.2 and later) in
shadcn's look. The list is a FieldSet, and its legend is a FieldLegend, in each style. Each item
is a row of Fields. Its buttons come after the Fields, in line with the controls, also when a
Field shows an error. In a list narrower than 24rem, the Fields stack and the buttons go under
them. Put `{{asButton}}` on the buttons to make them Joinery Buttons. Without it, they look like
the outline Button of the style. The tests and the guide use Formwright 4.2.
