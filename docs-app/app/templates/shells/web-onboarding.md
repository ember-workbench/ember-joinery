# Onboarding

A flow of four steps, one at a time, with a step indicator.

<Example @name="web-onboarding" @title="web-onboarding" @block={{true}} @blockHeight={{800}} />

The shell is an [App Shell](/components/app-shell.md) with a header and one centred column. The
column has a step indicator (a [Progress](/components/progress.md) and "Step 2 of 4"), the step's
heading and the step. The steps are a workspace name ([Input](/components/input.md)), a repeatable
email [Field](/components/field.md), and plan cards in a [Radio Group](/components/radio-group.md).
The last step shows a summary. Below the step are the Back, Skip and Continue
[Buttons](/components/button.md).

Pick 375 to see the shell on a phone. Press Glass to see the shell as glass.

## Installation

No package exports the shells. Copy the files from the Template tab into your app. The
shell uses these packages:

```bash
pnpm add @ember-joinery/ember lucide
```

The shell uses Tailwind utilities for its layout. See
[Installation](/getting-started/installation.md) for a Tailwind app.

## Files

| File                                | What it is                                                         |
| ----------------------------------- | ------------------------------------------------------------------ |
| `web-onboarding.gts`                | The page: the shell, the answers, the current step and the buttons |
| `web-onboarding/step-indicator.gts` | `StepIndicator`: the progress bar and the live "Step 2 of 4" text  |
| `web-onboarding/workspace-step.gts` | `WorkspaceStep`: the workspace name, and the address it makes      |
| `web-onboarding/invite-step.gts`    | `InviteStep`: one email field for each teammate, and "Add another" |
| `web-onboarding/plan-step.gts`      | `PlanStep`: the plans, as cards in a radio group                   |
| `web-onboarding/data.ts`            | The steps and the plans                                            |

The page component holds each answer, so Back shows a step with its answer. The Continue button
on the last step does nothing here. Go to your app from the `next` action.

## Phone mode

This shell has no navigation, so it has no drawer and no tab bar. Below the `md` breakpoint, the
column has the full width. The buttons are in a sticky bar at the bottom of the screen. The bar is a
material. Its padding uses `--jn-safe-bottom`, so nothing is below the home indicator. Each button
is 44px tall.

## Glass

The header is a material, and the step scrolls below it. On a phone, the bar of buttons is a
material too, and a long step scrolls below it. From the `md` breakpoint, the buttons are a
plain row in the column, and the row draws no glass. See
[Materials](/getting-started/materials.md).

## With the router

Make each step a route. Keep the answers in a service. Back and Skip are then links:

```gts
<LinkTo @route="onboarding.invite" class="…">Back</LinkTo>
```

Move focus to the step's heading after each transition, as the `go` method does here.

## Accessibility

- "Step 2 of 4" is in a `role="status"` element, a polite live region. A screen reader says it
  when the step changes. The progress bar has a name (`aria-label`).
- When the step changes, focus moves to the step's heading, the page's one `<h1>`. The heading
  has `tabindex="-1"` for this.
- The plans are a radio group with a name. Each radio has its card's title as its name.
- Each email field has a label ("Teammate 1"), and each remove button has a name.
- The buttons are in a `<form>`, so Enter in a field continues.

## Testing

The shell's test uses `AppShellHarness` as the base of a page object. The test also uses
`ProgressHarness`, `InputHarness`, `RadioGroupHarness` and `ButtonHarness`. See the Test tab. The
test covers the four steps, the live region, the focus on each heading and Skip. It also covers the
sticky bar on a phone at 375px, the right-to-left layout and the materials.
