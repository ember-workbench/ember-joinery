import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import { As, type TagName } from '@ember-joinery/primitives/as'
import { idFor } from '@ember-joinery/primitives/id'
import { part, type PartModifier } from '@ember-joinery/primitives/part'

export interface AppLauncherIconSignature {
  Blocks: { default: [] }
  Element: HTMLSpanElement
}

const AppIcon: TOC<AppLauncherIconSignature> = <template>
  <span aria-hidden="true" data-jn-app-launcher-icon ...attributes>{{yield}}</span>
</template>

export interface AppLauncherLinkSignature {
  Blocks: { default: [] }
  Element: HTMLAnchorElement
}

const Link: TOC<AppLauncherLinkSignature> = <template>
  {{! eslint-disable-next-line ember/template-link-href-attributes -- The caller gives the href. }}
  <a data-jn-app-launcher-link ...attributes>{{yield}}</a>
</template>

const link: PartModifier<HTMLAnchorElement> = part<HTMLAnchorElement>(() => ({
  attributes: { 'data-jn-app-launcher-link': true },
}))

export interface AppLauncherTitleSignature {
  Blocks: { default: [] }
  Element: HTMLSpanElement
}

const Title: TOC<AppLauncherTitleSignature> = <template>
  <span data-jn-app-launcher-title ...attributes>{{yield}}</span>
</template>

export interface AppLauncherDescriptionSignature {
  Blocks: { default: [] }
  Element: HTMLParagraphElement
}

const Description: TOC<AppLauncherDescriptionSignature> = <template>
  <p data-jn-app-launcher-description ...attributes>{{yield}}</p>
</template>

/** What an app yields: its parts. Other content goes under them, such as a badge or counts. */
export interface AppLauncherAppParts {
  /** The icon of the app: an `<img>` that fills it, or an `<Icon>` on its background colour. */
  Icon: typeof AppIcon
  /** The name of the app, as a link that covers the whole app. */
  Link: typeof Link
  /** `<LinkTo {{app.link}}>`: makes your own link the link of the app. */
  link: typeof link
  /** The name of an app that a person cannot open yet. Use it in place of `Link`. */
  Title: typeof Title
  /** One or two sentences about the app. */
  Description: typeof Description
}

export interface AppLauncherAppSignature {
  Blocks: { default: [AppLauncherAppParts] }
  Element: HTMLLIElement
}

const App: TOC<AppLauncherAppSignature> = <template>
  <li data-jn-app-launcher-app ...attributes>{{yield
      (hash Icon=AppIcon Link=Link link=link Title=Title Description=Description)
    }}</li>
</template>

/** What a group yields: its apps. */
export interface AppLauncherGroupParts {
  /** One app: a list item. */
  App: typeof App
}

export interface AppLauncherGroupSignature {
  Args: {
    /** The heading of the group, which names it. With no title, the group has no heading. */
    title?: string
    /** The tag of the heading. Default `h2`. */
    titleAs?: TagName
  }
  Blocks: { default: [AppLauncherGroupParts] }
  Element: HTMLElement
}

class Group extends Component<AppLauncherGroupSignature> {
  get headingId(): string {
    return idFor(this, 'heading')
  }

  <template>
    <section aria-labelledby={{if @title this.headingId}} data-jn-app-launcher-group ...attributes>
      {{#if @title}}
        <As
          @as={{if @titleAs @titleAs "h2"}}
          id={{this.headingId}}
          data-jn-app-launcher-heading
        >{{@title}}</As>
      {{/if}}
      {{! Safari does not read a list with no bullets as a list, unless it has the role. }}
      <ul role="list" data-jn-app-launcher-list>{{yield (hash App=App)}}</ul>
    </section>
  </template>
}

/** What an app launcher yields: its groups. */
export interface AppLauncherParts {
  /** A group of apps, with a heading when it has a `@title`. */
  Group: typeof Group
}

export interface AppLauncherSignature {
  Args: {
    /** Its name, for `AppLauncherHarness` (`data-test-jn-name`). */
    name?: string
  }
  Blocks: { default: [AppLauncherParts] }
  Element: HTMLDivElement
}

/**
 * The home screen of a set of apps: groups of tiles, each with an icon, a name and a description.
 * Joinery's own (shadcn/ui has none).
 *
 *   <AppLauncher as |launcher|>
 *     <launcher.Group @title="Work" as |group|>
 *       <group.App as |app|>
 *         <app.Icon><img src="/mail.svg" alt="" /></app.Icon>
 *         <LinkTo @route="mail" {{app.link}}>Mail</LinkTo>
 *         <app.Description>Read and write messages.</app.Description>
 *       </group.App>
 *     </launcher.Group>
 *   </AppLauncher>
 *
 * The link covers the whole app, and its accessible name is only its text. A control that you put
 * in an app stays above the link. An app with a `Title` and no `Link` is one that a person cannot
 * open yet. It wraps the caller's content, so it is a wrapper for the harnesses
 * (`data-test-jn-wrapper`).
 *
 * `--app-launcher-app-width` sets the smallest width of an app. Set `--app-launcher-icon-size` on
 * the launcher or on an app, because the space beside the icon follows it. Set
 * `--app-launcher-icon-background` and `--app-launcher-icon-color` on an icon or above it.
 */
const AppLauncher: TOC<AppLauncherSignature> = <template>
  <div
    data-jn-app-launcher
    data-test-jn="app-launcher"
    data-test-jn-wrapper
    data-test-jn-name={{@name}}
    ...attributes
  >{{yield (hash Group=Group)}}</div>
</template>

export default AppLauncher
