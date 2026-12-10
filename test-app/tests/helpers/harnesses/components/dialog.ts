import {
  ButtonHarness,
  DialogHarness,
  IconHarness,
  InputHarness,
  child,
} from '@ember-joinery/test-support'

/** A dialog, with the parts of its content that the harness does not give. */
export class DialogParts extends DialogHarness {
  /** The content's `<d.Header>`. */
  get header(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="dialog-header"]') ?? null
  }

  /** The content's `<d.Footer>`. */
  get footer(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="dialog-footer"]') ?? null
  }

  /** A `<d.Close>` of the content's own, not the close button in the corner. */
  get closePart(): HTMLElement | null {
    return this.content?.querySelector('[data-slot="dialog-close"]:not(.jn-dialog-close)') ?? null
  }
}

/** An icon, with the circle that lucide's circle-x draws. */
export class CircleIcon extends IconHarness {
  /** The `<circle>` in the icon. */
  get circle(): SVGCircleElement | null {
    return this.element.querySelector('circle')
  }
}

/** The page object a reader would write for this dialog. */
export class EditProfile extends DialogParts {
  static override named = 'edit-profile'
  @child(InputHarness, 'name') declare name: InputHarness
  @child(ButtonHarness, 'save') declare save: ButtonHarness
}
