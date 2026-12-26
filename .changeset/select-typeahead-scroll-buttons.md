---
'@ember-joinery/primitives': patch
---

`Select`: when typeahead moves focus in a long open list, the scroll buttons show or hide at once. Before, they followed one frame late, on the scroll event of the list.
