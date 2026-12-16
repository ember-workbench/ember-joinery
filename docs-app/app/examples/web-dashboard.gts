import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { ChartBar, Download } from 'lucide'
import {
  AppShell,
  Button,
  Empty,
  Icon,
  Page,
  Select,
  ShellToolbarItems,
  SidebarProvider,
  Tabs,
} from '@ember-joinery/ember'
import { isRTL } from '@ember-joinery/primitives/direction'
import { part } from '@ember-joinery/primitives/part'
import AppSidebar from './web-dashboard/app-sidebar.gts'
import BarChart from './web-dashboard/bar-chart.gts'
import MetricCards from './web-dashboard/metric-cards.gts'
import RecentActivity from './web-dashboard/recent-activity.gts'
import SiteHeader from './web-dashboard/site-header.gts'
import TrafficChannels from './web-dashboard/traffic-channels.gts'
import { METRICS, RANGES, type Metric } from './web-dashboard/data.ts'

/**
 * A dashboard in the full-height sidebar frame. The `SidebarProvider` goes round the
 * `AppShell`, and the `Tabs` go round the `Page`, so the tab list can be in the page's header.
 */
export default class WebDashboard extends Component {
  /** The date range of the metrics: a `value` of `RANGES`. */
  @tracked range = '30d'

  /** Whether the text runs right to left. The Sidebar's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get metrics(): Metric[] {
    return METRICS[this.range]!
  }

  setRange = (range: string) => (this.range = range)

  /** Reads the direction at the shell, and again each time a `dir` attribute changes. */
  watchDirection = part(() => ({
    element: element => {
      const read = () => {
        if (!this.isDestroying && isRTL(element) !== this.rtl) this.rtl = !this.rtl
      }
      // Not during this render, which has read `rtl` already.
      queueMicrotask(read)
      const observer = new MutationObserver(read)
      observer.observe(element.ownerDocument.documentElement, {
        attributes: true,
        attributeFilter: ['dir'],
        subtree: true,
      })
      return () => observer.disconnect()
    },
  }))

  <template>
    <SidebarProvider {{this.watchDirection}} as |sidebar|>
      <AppShell @layout="alt" @fullscreen={{true}} as |shell|>
        <shell.Sidebar @material={{true}}>
          <AppSidebar @sidebar={{sidebar}} @side={{if this.rtl "right" "left"}} />
        </shell.Sidebar>
        <shell.Header class="gap-2 px-3">
          <SiteHeader @sidebar={{sidebar}} @hasToolbar={{shell.hasToolbar}} />
        </shell.Header>
        {{! With a rail, the sidebar trigger is in it, and Export goes to it too. }}
        <shell.Toolbar><sidebar.Trigger /></shell.Toolbar>
        <shell.Main>
          <Tabs @defaultValue="overview" as |tabs|>
            <Page as |page|>
              <page.Header>
                <page.Title>Dashboard</page.Title>
                <page.Description>How your product does, at a glance.</page.Description>
                <page.Actions>
                  <Select @value={{this.range}} @onValueChange={{this.setRange}} as |s|>
                    <s.Trigger aria-label="Date range" class="w-40 max-md:h-11 max-md:flex-1">
                      <s.Value />
                    </s.Trigger>
                    <s.Content>
                      {{#each RANGES as |range|}}
                        <s.Item @value={{range.value}}>{{range.label}}</s.Item>
                      {{/each}}
                    </s.Content>
                  </Select>
                  <ShellToolbarItems>
                    <Button @variant="outline" class="max-md:h-11">
                      <Icon @icon={{Download}} />
                      Export
                    </Button>
                  </ShellToolbarItems>
                </page.Actions>
                <page.HeaderFooter>
                  <tabs.List class="max-md:h-11">
                    <tabs.Trigger @value="overview">Overview</tabs.Trigger>
                    <tabs.Trigger @value="analytics">Analytics</tabs.Trigger>
                    <tabs.Trigger @value="reports">Reports</tabs.Trigger>
                  </tabs.List>
                </page.HeaderFooter>
              </page.Header>
              <page.Body>
                <tabs.Content @value="overview">
                  <div class="flex flex-col gap-4">
                    <MetricCards @metrics={{this.metrics}} />
                    <BarChart />
                    <RecentActivity />
                  </div>
                </tabs.Content>
                <tabs.Content @value="analytics">
                  <TrafficChannels />
                </tabs.Content>
                <tabs.Content @value="reports">
                  <Empty class="min-h-80 border border-dashed" as |e|>
                    <e.Header>
                      <e.Media @variant="icon">
                        <Icon @icon={{ChartBar}} />
                      </e.Media>
                      <e.Title>No reports yet</e.Title>
                      <e.Description>
                        Save a view of the dashboard as a report, and it shows here.
                      </e.Description>
                    </e.Header>
                  </Empty>
                </tabs.Content>
              </page.Body>
            </Page>
          </Tabs>
        </shell.Main>
      </AppShell>
    </SidebarProvider>
  </template>
}
