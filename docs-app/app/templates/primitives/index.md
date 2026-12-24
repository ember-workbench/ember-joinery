# Primitives

`@ember-joinery/primitives` is the headless layer under Joinery's components. It holds their
behaviour, focus management, keyboard handling and ARIA, with no styles. When you bring your own
design, use a primitive on its own, as you would use ember-primitives or Radix.

It also covers every feature of
[ember-primitives](https://github.com/universal-ember/ember-primitives) and its non-visual
utilities. Each has one subpath export (`@ember-joinery/primitives/<feature>`).

<SectionList @section="primitives" />

## Layout rules and your CSS layers

[Scroller](/primitives/scroller.md), [Zoetrope](/primitives/zoetrope.md),
[Hero](/primitives/hero.md) and [Sticky Footer](/primitives/sticky-footer.md) need a few rules
to work. These are a track that scrolls sideways, a grid and a size. The rules come with the
component, and you import nothing. When the component first renders, the document (or the shadow
root) adopts them as a style sheet. They are in `@layer joinery`, at no specificity, so your CSS
wins:

- your CSS outside any layer always does;
- your layers do when `joinery` comes before them. A layer's place is where the page first names
  it. An adopted style sheet comes after all of the page's own style sheets. `joinery.css` names
  the layer, and so does the [Tailwind setup on
  Installation](/getting-started/installation.md#tailwind-apps). With either, there is nothing
  to do.

If nothing names it first, `joinery` is the last layer, and it wins over every layer of yours.
That includes Tailwind's utilities, so `<Hero class="h-80">` keeps the viewport's height. An app
can use the primitives without `joinery.css`. Then name the layer before your own layers, at the
top of your first style sheet:

```css
/* Layers named first lose. With Tailwind: */
@layer theme, base, joinery, components, utilities;

/* With no layers of your own, there is nothing to do. With some: */
@layer joinery, my-app;
```
