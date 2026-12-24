import { ButtonHarness, DrawerHarness } from '@ember-joinery/test-support'

export class GoalDrawer extends DrawerHarness {
  button(text: string): ButtonHarness {
    return this.findAll(ButtonHarness).find(button => button.label === text)!
  }

  get goal(): string {
    return this.content!.querySelector('.text-7xl')!.textContent!.trim()
  }
}
