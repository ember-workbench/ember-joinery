import { render } from '@ember/test-helpers'
import {
  ButtonHarness,
  SelectHarness,
  StatusBarHarness,
  TextareaHarness,
  TitleBarHarness,
  WindowFrameHarness,
  child,
} from '@ember-joinery/test-support'
import { Example } from 'docs-app/components/example'
import { GuideFrame } from 'docs-app/tests/helpers/harnesses/examples/guide-frame'

/** The shell, as a page object: the window is its root. */
export class Shell extends WindowFrameHarness {
  @child(TitleBarHarness) declare bar: TitleBarHarness
  @child(StatusBarHarness) declare status: StatusBarHarness
  @child(TextareaHarness) declare editor: TextareaHarness
  @child(SelectHarness) declare encoding: SelectHarness

  /** The action at the end of the title bar. */
  get save(): ButtonHarness {
    return new ButtonHarness({ within: this.bar.trailing! })
  }

  /** The number of `main` landmarks in the window. */
  get mainLandmarks(): number {
    return this.element.querySelectorAll('main').length
  }

  /** The number of `h1` headings in the window. */
  get topHeadings(): number {
    return this.element.querySelectorAll('h1').length
  }

  /** The editor's width, and the body's width inside its borders, as layout gives them. */
  get editorWidth(): number {
    return this.editor.element.offsetWidth
  }

  get bodyWidth(): number {
    return this.body.clientWidth
  }

  /** The heights of the save button and of the encoding trigger, on the page. */
  get saveHeight(): number {
    return this.save.element.getBoundingClientRect().height
  }

  get encodingHeight(): number {
    return this.encoding.trigger.getBoundingClientRect().height
  }
}

/** The example in the guide's frame at 375px, as its width switcher shows it: the frame's body. */
export async function phoneFrame(name: string): Promise<HTMLElement> {
  await render(
    <template>
      <Example @name={{name}} @title={{name}} @block={{true}} @blockHeight={{760}} />
    </template>,
  )
  return new GuideFrame().phoneBody('[data-jn-window-frame]')
}
