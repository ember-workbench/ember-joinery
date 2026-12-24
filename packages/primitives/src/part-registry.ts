/*
 * How the parts of a parent reach the parent. Glimmer has no context, so a parent yields its
 * parts curried with itself (`<chart.Series>`, `<t.Column>`, `<c.Area>`), and each part adds
 * itself to the parent's registry in its constructor. The parent renders the block before
 * anything that reads the registry, so every part has registered by the time the parent reads
 * them in the same render.
 *
 * Glimmer's debug build forbids changing tracked state that the same render has already read
 * ("You attempted to update `revision`… but it had already been used previously in the same
 * computation"). A registration sets `revision`, so nothing may read `items` earlier in a render
 * than the block that registers: not in the first render, and not in a later one, where a part
 * the block adds inside an `{{#if}}` registers while the render revalidates the template in
 * order. So a parent reads its parts only after its `{{yield}}`. An attribute on the wrapper is
 * evaluated before the block, and in a later render so is a modifier on it: either would trip
 * it, so a parent whose wrapper reads its parts renders the block that registers before the
 * wrapper (the questionnaire does). And a registration never reads what it
 * writes: the list is a plain array, and `add()` and `remove()` only set the revision.
 */
import { tracked } from '@glimmer/tracking'

/**
 * The parts of one parent, in the order they were added: the registry of a chart, a data table
 * or a questionnaire. A part adds itself in its constructor and removes itself when it is
 * destroyed; the parent reads `items` after its block.
 *
 *   readonly columns = new PartRegistry<ColumnDeclaration>()
 *   // In the constructor of a declaration:
 *   args.registry.add(this)
 *   // In the parent, after its block:
 *   this.columns.items
 */
export class PartRegistry<T> {
  #items: T[] = []
  #counter = 0
  @tracked private revision = 0

  /** Every registered item, in the order they were added. A new list after each change. */
  get items(): readonly T[] {
    void this.revision
    return this.#items
  }

  /** Adds an item at the end. */
  add(item: T): void {
    this.#items = [...this.#items, item]
    this.revision = ++this.#counter
  }

  /** Removes an item. An item that is not there changes nothing. */
  remove(item: T): void {
    if (!this.#items.includes(item)) return
    this.#items = this.#items.filter(other => other !== item)
    this.revision = ++this.#counter
  }
}
