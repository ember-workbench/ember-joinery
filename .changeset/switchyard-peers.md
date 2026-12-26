---
'@ember-joinery/auth': minor
'@ember-joinery/carousel': minor
'@ember-joinery/chart': minor
'@ember-joinery/code-block': minor
'@ember-joinery/data-table': minor
'@ember-joinery/ember': minor
'@ember-joinery/file-upload': minor
'@ember-joinery/formwright': minor
'@ember-joinery/maskito': minor
'@ember-joinery/power-calendar': minor
'@ember-joinery/primitives': minor
'@ember-joinery/scene': minor
'@ember-joinery/skills': patch
'@ember-joinery/tiptap': minor
'ember-joinery': minor
---

`@switchyard-ts/core` and `@switchyard-ts/ember` are now peer dependencies, so an app that also uses
Switchyard loads one copy. Two copies gave the warning "The waiter name
'@switchyard-ts/ember:after' is already in use". The range now accepts Switchyard 0.9.

Add the packages to your app: `pnpm add @switchyard-ts/core @switchyard-ts/ember @real-enums/core`.
npm 7 and later and pnpm 8 and later install a missing peer for you. `ember-joinery add` installs
them with the copies.
