import Component from '@glimmer/component'
import { Presence } from '@ember-joinery/primitives/presence'
import { ShellSplashState, type ShellHost } from '@ember-joinery/primitives/shell'

/**
 * The `content` of the viewport tag that the shell needs. Without `minimum-scale=1` and
 * `shrink-to-fit=no`, iOS makes the page smaller to fit the part of the document that is in the
 * system strip. `viewport-fit=cover` lets the page draw under the system areas.
 *
 *   <meta name="viewport" content="width=device-width, initial-scale=1, minimum-scale=1, shrink-to-fit=no, viewport-fit=cover">
 */
export const SHELL_VIEWPORT =
  'width=device-width, initial-scale=1, minimum-scale=1, shrink-to-fit=no, viewport-fit=cover'

/**
 * The head script of the shell: put it in a `<script>` in the `<head>` of the server's HTML,
 * before the style sheets. It sets `--jn-shell-strip`, `--jn-shell-page-width` and
 * `--jn-shell-height` on `<html>` before the first paint, so a splash in the HTML
 * (`<div data-jn-shell-splash>…</div>`, a child of `<body>`) is in the middle of the whole
 * screen from its first frame, the system strip included. `AppShell` sets the same properties
 * on itself when it renders, and hides that splash when the app is ready.
 *
 * At launch the installed app's page has the size of `screen` for a moment, so the script takes
 * the posture from the outer size, which is true from the start.
 *
 * shortcut: the sizes of the iPhone Duo are in the script, as in `devicePosture()`; replace
 * them when WebKit says what the strip is.
 */
export const SHELL_HEAD_SCRIPT = `(function () {
  var installed = matchMedia('(display-mode: standalone)').matches || navigator.standalone === true;
  var gap = outerWidth - innerWidth, strip = 0;
  if (gap >= 40 && gap <= 200) strip = installed ? gap : 0;
  else {
    var short = Math.min(outerWidth, outerHeight), long = Math.max(outerWidth, outerHeight);
    var closed = short === 466 && long === 678, openWide = outerWidth === 951 && outerHeight === 669;
    var early = gap === 0 || (innerWidth === screen.width && innerHeight === screen.height);
    strip = installed && early && (closed || openWide) ? 84 : 0;
  }
  var root = document.documentElement.style;
  root.setProperty('--jn-shell-strip', strip + 'px');
  if (strip) root.setProperty('--jn-shell-page-width', outerWidth - strip + 'px');
  if (installed && outerHeight) root.setProperty('--jn-shell-height', outerHeight + 'px');
})();`

export interface ShellSplashSignature {
  Args: {
    /** Set by the shell. */
    host: ShellHost
  }
  Blocks: {
    /** The mark: an image or a logo. It is in the middle of the whole screen. */
    default: []
  }
  Element: HTMLDivElement
}

/**
 * The splash of the shell, yielded as `shell.Splash`: it covers the whole screen, the system
 * strip too, with its mark in the middle, until the app is ready (`AppShell`'s `@ready`). Then
 * it fades.
 *
 *   <shell.Splash><img src="/icon.png" alt="" width="112" height="112" /></shell.Splash>
 *
 * It renders when the app does. For a splash from the first frame, put the same element in the
 * server's HTML with `SHELL_HEAD_SCRIPT`: see there.
 */
export default class ShellSplash extends Component<ShellSplashSignature> {
  get isShowing(): boolean {
    return this.args.host.machine?.splash === ShellSplashState.Showing
  }

  <template>
    <Presence @present={{this.isShowing}} as |presence|>
      <div
        aria-hidden="true"
        data-jn-shell-splash
        data-state={{if this.isShowing "open" "closed"}}
        data-test-jn="shell-splash"
        ...attributes
        {{presence.ref}}
      >{{yield}}</div>
    </Presence>
  </template>
}
