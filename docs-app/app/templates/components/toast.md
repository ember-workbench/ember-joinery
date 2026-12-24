# Toast

A short message that shows for a limited time.

Upstream deprecated the toast component. Use the [sonner](/components/sonner.md) component
instead.

## In Joinery

Joinery has one toast: [Sonner](/components/sonner.md)'s. Use `toast()` to show a toast from
anywhere, and `<Toaster>` to render the toasts. Both come from `@ember-joinery/ember`. There is no
separate Toast component, like upstream's deprecated one. This page is here so that the guide's
components match ui.shadcn.com's.

```gts
import { Toaster, toast } from '@ember-joinery/ember'

toast('Event has been created', { description: 'Sunday at 9:00 AM' })
```

Upstream's page has no examples. Sonner's page has all the examples, its API and its harnesses.
[Toast](/primitives/toast.md) in the primitives is the headless part under it.

## Upstream

shadcn/ui's [Toast](https://ui.shadcn.com/docs/components/radix/toast) page, at
shadcn-ui/ui@8ab2771, which points to Sonner.
