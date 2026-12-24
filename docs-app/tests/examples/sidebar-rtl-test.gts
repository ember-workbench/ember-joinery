import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DropdownMenuHarness } from '@ember-joinery/test-support'
import SidebarRtl from 'docs-app/examples/sidebar-rtl'
import { RtlSidebar } from 'docs-app/tests/helpers/harnesses/examples/sidebar-rtl'

/** The avatar's initials, upstream's 4.34:1 (see the Avatar page's Accessibility notes). */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }

const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]']],
  runOnly: ['color-contrast'],
}

module('Example | sidebar-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, right to left: the sidebar on the right', async function () {
    await render(
      <template>
        <div dir="rtl"><SidebarRtl /></div>
      </template>,
    )
    const sidebar = new RtlSidebar()
    await sidebar.read('side').should.equal('right')
    await sidebar.attributeOf('container', 'dir').should.equal('rtl')
    await sidebar.styleOf('container', 'right').should.equal('0px')
    await sidebar.read('groupLabels').should.eql(['المنصة', 'المشاريع'])
    await sidebar.read('menuSubButtonLabels').should.eql(['السجل', 'المميز', 'الإعدادات'])
    const playground = sidebar.menuButton('ملعب')
    await playground.read('isExpanded').should.be.true()
    // open, the chevron points down, whichever way the text runs
    await sidebar.styleOf(sidebar.chevronOf('ملعب'), 'rotate').should.equal('90deg')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS)

    const project = sidebar.findAll(DropdownMenuHarness)[0]!
    await project.open()
    await project.read('items').should.eql(['عرض المشروع', 'مشاركة المشروع', 'حذف المشروع'])
    await project.close()
    await sidebar.toggle()
    await sidebar.read('collapsible').should.equal('icon')
  })
})
