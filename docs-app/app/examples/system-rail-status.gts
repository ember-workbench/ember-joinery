import Component from '@glimmer/component'
import { systemRail } from '@ember-joinery/primitives/system-rail'

/** Tells whether this screen has a system rail. Open it on the iPhone Duo outer screen to see one. */
export default class SystemRailStatus extends Component {
  rail = systemRail(this)

  <template>
    <p class="text-sm" data-test-rail-status>
      {{if this.rail.matches "This screen has a system rail." "This screen has no system rail."}}
    </p>
  </template>
}
