# Joinery

Contributor guide: [CONTRIBUTING.md](CONTRIBUTING.md). The gate is in its "The gate" section: run
it, don't assume it. The plan and every decision behind it: the PRD page
`docs/prd/2026-11-11-joinery-plan/index.html` (see "Plans and decisions").
Change a decision only with the maintainer's agreement, and record the change at the top of the
plan.

## Skillsaw

When working in this repository, use the Skillsaw skills that apply to your task.

## Port from upstream, not from memory

Joinery copies https://ui.shadcn.com/. Port from the upstream source at the commits pinned in
`upstream.json` (until that file exists, the plan's header has the pins).

- In shadcn-ui/ui `apps/v4/`: `registry/bases/radix/ui`, `registry/styles/style-*.css`,
  `examples/radix` and `content/docs/components/radix`, plus `registry/new-york-v4/charts` for
  charts.
- In universal-ember/ember-primitives: `ember-primitives/src`.

Before writing a component, read its `.tsx`, its style rules, its docs page, and every example
that page references.

## A component ships whole

A component is done only when it has all of these, in the same PR:

- its harness class in `@ember-joinery/test-support` (or its add-on's `/test-support`);
- its own tests, written with that harness, ending in an axe audit, and covering its WAI-ARIA
  keyboard pattern;
- a guide page with every upstream example for it, each one tested with the harness;
- a parity mapping for each of those examples in `parity/map/<component>.json`;
- a changeset.

A core component is copyable with `npx ember-joinery add` with nothing to do: the CLI's
registry is generated from `packages/ember/src`, and `scripts/cli-registry.test.mjs` checks it.
Its guide page shows the copy command (`docs-app/tests/unit/copy-commands-test.ts`).

The full checklist is "Definition of done for every component" in the plan.

## Keep upstream.json honest

`upstream.json` changes only in a sync PR, and that PR ports everything that changed upstream
between the old commit and the new one.

## Keep the website in sync

The site at `docs/site/` is hand-written HTML, not generated. When a change touches anything it
shows (packages, components, arguments, an API used in one of its snippets), update `docs/site/`
in the same PR. The live demo is `test-app/app`.

## Keep the guide in sync

The guide (`docs-app/`) documents every public component, argument, primitive and harness, each
with a live, tested example. A change to the public API updates its guide page and example in the
same PR. See "The guide" in CONTRIBUTING.md.

## Plans and decisions

The plans are skillsaw pages: one HTML file for each, and the HTML is the source. The Joinery
plan is `docs/prd/2026-11-11-joinery-plan/index.html`, and the plan of the copy CLI
(`npx ember-joinery add`) is `docs/prd/2026-11-20-copy-components-cli/index.html`.
`docs/index.html` is the knowledge base of these pages. They are on the site at
https://ember-workbench.dev/joinery/docs/index.html. Do not write a new plan or ADR in Markdown.

- A new plan: `npx @skillsaw/cli prd new <slug> --title "<Title>" --owner "<Owner>"`. A new
  decision: `npx @skillsaw/cli adr new <slug> --title "<Decision>" --owner "<Deciders>" --prd docs/prd/<dir>`.
- After you edit a page: `npx @skillsaw/cli prd build <file>` (or `adr build`), then
  `npx @skillsaw/cli tree build`. Do not edit `docs/prd/index.html`, `docs/index.html` or
  `docs/*/_assets/`: the CLI writes them.
- `docs/tree.json` places the pages in the knowledge base. Its `up` link goes to the Ember
  Workbench knowledge base.
- The pages that came from Markdown keep the text of the Markdown file. A section that the
  Markdown file did not have says "Not recorded in the original plan", so `prd check` reports
  those sections.

## Prose

Write the site and the guide at about 80% strictness to ASD-STE100 Simplified Technical English:

- Use the active voice. Use the imperative for instructions.
- Use simple, common words: "use", not "utilize"; "show", not "display".
- Keep each sentence under 20 words. Put one action in each sentence.
- Remove fluff, filler adjectives, jokes and ambiguity. Write "do not", not "don't".

Code, commands, identifiers, quoted text and the UI copy of examples stay as they are.
