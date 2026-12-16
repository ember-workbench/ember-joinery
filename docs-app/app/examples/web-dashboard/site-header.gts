import type { TOC } from '@ember/component/template-only'
import { Bell } from 'lucide'
import { Breadcrumb, Button, Icon, Separator, type SidebarBlockParams } from '@ember-joinery/ember'
import { PRODUCT } from './data.ts'

/** The content of the shell's header: the sidebar's trigger, a breadcrumb, the notifications. */
const SiteHeader: TOC<{
  Args: {
    sidebar: SidebarBlockParams
    /** Whether the shell has a rail. The sidebar's trigger is then in the rail. */
    hasToolbar?: boolean
  }
}> = <template>
  {{#unless @hasToolbar}}
    <@sidebar.Trigger class="max-md:size-11" />
    <Separator @orientation="vertical" class="mx-1 data-[orientation=vertical]:h-4" />
  {{/unless}}
  <Breadcrumb class="min-w-0 flex-1" as |crumbs|>
    <crumbs.List>
      <crumbs.Item class="max-md:hidden">
        <crumbs.Link href="#">{{PRODUCT}}</crumbs.Link>
      </crumbs.Item>
      <crumbs.Separator class="max-md:hidden" />
      <crumbs.Item>
        <crumbs.Page>Dashboard</crumbs.Page>
      </crumbs.Item>
    </crumbs.List>
  </Breadcrumb>
  <Button @variant="ghost" @size="icon-sm" class="max-md:size-11" aria-label="Notifications">
    <Icon @icon={{Bell}} />
  </Button>
</template>

export default SiteHeader
