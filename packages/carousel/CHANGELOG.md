# @ember-joinery/carousel

## 2.6.1

### Patch Changes

- Updated dependencies [4173e31]
  - @ember-joinery/ember@2.6.1
  - @ember-joinery/primitives@2.6.1
  - @ember-joinery/test-support@2.6.1

## 2.6.0

### Patch Changes

- Updated dependencies [5cde341]
  - @ember-joinery/ember@2.6.0
  - @ember-joinery/test-support@2.6.0
  - @ember-joinery/primitives@2.6.0

## 2.5.0

### Patch Changes

- Updated dependencies [e639a7a]
- Updated dependencies [fd47ec7]
- Updated dependencies [e639a7a]
- Updated dependencies [e639a7a]
- Updated dependencies [c9fcee8]
- Updated dependencies [499874c]
- Updated dependencies [e639a7a]
- Updated dependencies [499874c]
- Updated dependencies [fd47ec7]
- Updated dependencies [5ca0417]
  - @ember-joinery/primitives@2.5.0
  - @ember-joinery/ember@2.5.0
  - @ember-joinery/test-support@2.5.0

## 2.4.0

### Patch Changes

- Updated dependencies [fd770a5]
- Updated dependencies [fd770a5]
  - @ember-joinery/ember@2.4.0
  - @ember-joinery/primitives@2.4.0
  - @ember-joinery/test-support@2.4.0

## 2.3.0

### Patch Changes

- Updated dependencies [89e582f]
- Updated dependencies [72655c4]
  - @ember-joinery/ember@2.3.0
  - @ember-joinery/primitives@2.3.0
  - @ember-joinery/test-support@2.3.0

## 2.2.0

### Patch Changes

- Updated dependencies [e5e925a]
- Updated dependencies [9d7f1d9]
  - @ember-joinery/primitives@2.2.0
  - @ember-joinery/ember@2.2.0
  - @ember-joinery/test-support@2.2.0

## 2.1.0

### Patch Changes

- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [f59c90e]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
- Updated dependencies [bd67b62]
  - @ember-joinery/ember@2.1.0
  - @ember-joinery/primitives@2.1.0
  - @ember-joinery/test-support@2.1.0

## 2.0.0

### Patch Changes

- 26f54c4: The homepage and the docs links are now on https://ember-workbench.dev/.
- Updated dependencies [23d3bca]
- Updated dependencies [23d3bca]
- Updated dependencies [50c23df]
- Updated dependencies [26f54c4]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
- Updated dependencies [48e66e2]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [50c23df]
- Updated dependencies [23d3bca]
  - @ember-joinery/ember@2.0.0
  - @ember-joinery/primitives@2.0.0
  - @ember-joinery/test-support@2.0.0

## 1.1.0

### Patch Changes

- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
- Updated dependencies [9728270]
  - @ember-joinery/ember@1.1.0
  - @ember-joinery/test-support@1.1.0
  - @ember-joinery/primitives@1.1.0

## 1.0.1

### Patch Changes

- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
- Updated dependencies [2b887bf]
  - @ember-joinery/primitives@1.0.1
  - @ember-joinery/ember@1.0.1
  - @ember-joinery/test-support@1.0.1

## 1.0.0

### Major Changes

- a73065d: `@ember-joinery/carousel` is a new add-on: shadcn's Carousel, on Embla's framework-agnostic
  `embla-carousel`. `Carousel` takes upstream's `@orientation`, `@opts`, `@plugins` and `@setApi`,
  and yields `Content`, `Item`, `Previous` and `Next` (with `item`, `previous` and `next`
  modifiers) and what upstream's `useCarousel()` returns: `api`, `canScrollPrev`, `canScrollNext`,
  `scrollPrev`, `scrollNext`, `scrollTo` and `orientation`. It takes its direction from the
  nearest `dir` and follows it, flips the arrow keys right to left, takes the up and down arrows
  when vertical, names each slide by its place (`@slideLabel`), and reinitializes in place when
  its options or plugins change. `{{embla}}` is its headless part, for markup of your own. Its
  `/test-support` has `CarouselHarness`, and `settled()` waits for a carousel to come to rest.
  `@ember-joinery/ember`'s style sheets style its parts.

### Minor Changes

- 17c5b5c: The add-ons' built-in strings go through the app's translator, each package's in its own
  `<package>/messages`: Carousel's role descriptions, slide names (`{index} of {count}`) and step
  buttons; Code Block's Copy and Copied; File Upload's prompt, hint, drop label, its rejected,
  left-out, remove, retry and progress names, Upload failed and `FILE`; Phone Input's country
  picker's name; Power Calendar's month buttons, its calendars' names and the pickers' placeholder,
  trigger names and range (`{from} – {to}`); the Rich Text Editor's toolbar, text styles,
  tools and its shortcuts' Ctrl, Shift and Alt. An argument still wins. File Upload's, Phone Input's and Power Calendar's `@locale`
  default to the translator's. Chart and Data Table show no strings of their own.

### Patch Changes

- a53c07b: Type checks in package source use `@sindresorhus/is` (`isString`, `isFunction`, …) instead of `typeof`, and a lint rule keeps it that way. `@sindresorhus/is` is a new runtime dependency, so `ember-joinery add` now installs it into the app for most components, `icon` included. `isNumber` rejects `NaN`, so a `NaN` reaching a numeric check now takes the non-number branch.
- 99eab0c: Built-in strings follow a live change of the translator's `locale`: a carousel's slide names
  (`1 of 5`) and an input OTP's fallback name (`One-time password`) are set again in the new
  language, not only on the next render. A date range picker reads typed text with the range
  message it writes (`{from} – {to}`, or its translation), so a translated separator reads back,
  and a dash, a hyphen or `to` still split English.
- a73065d: Every package's tarball carries Joinery's `LICENSE.md` and `NOTICE`, with the licences and
  notices of what it ports (shadcn/ui, ember-primitives, sonner, recharts and the rest), copied in
  from the repository's root by the package's `prepack`.
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [17c5b5c]
- Updated dependencies [17c5b5c]
- Updated dependencies [99eab0c]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
- Updated dependencies [a73065d]
  - @ember-joinery/primitives@1.0.0
  - @ember-joinery/ember@1.0.0
  - @ember-joinery/test-support@1.0.0
