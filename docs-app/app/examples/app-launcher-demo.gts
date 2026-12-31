import type { TOC } from '@ember/component/template-only'
import { AppLauncher, Badge, Icon } from '@ember-joinery/ember'
import { Calendar, ChartLine, Folder, Mail } from 'lucide'

const AppLauncherDemo: TOC<{ Element: HTMLDivElement }> = <template>
  {{! Joinery's own: shadcn/ui has no AppLauncher. }}
  <AppLauncher class="w-full max-w-2xl" as |launcher|>
    <launcher.Group @title="Work" as |group|>
      <group.App as |app|>
        <app.Icon
          class="[--app-launcher-icon-background:var(--color-blue-700)] [--app-launcher-icon-color:white]"
        ><Icon @icon={{Mail}} /></app.Icon>
        <app.Link href="#mail">Mail</app.Link>
        <app.Description>Read and write messages.</app.Description>
      </group.App>
      <group.App as |app|>
        <app.Icon
          class="[--app-launcher-icon-background:var(--color-red-700)] [--app-launcher-icon-color:white]"
        ><Icon @icon={{Calendar}} /></app.Icon>
        <app.Link href="#calendar">Calendar</app.Link>
        <app.Description>Plan the week with the team.</app.Description>
      </group.App>
    </launcher.Group>
    <launcher.Group @title="Data" as |group|>
      <group.App as |app|>
        <app.Icon
          class="[--app-launcher-icon-background:var(--color-green-700)] [--app-launcher-icon-color:white]"
        ><Icon @icon={{Folder}} /></app.Icon>
        <app.Link href="#files">Files</app.Link>
        <app.Description>Keep and share documents.</app.Description>
      </group.App>
      <group.App as |app|>
        <app.Icon><Icon @icon={{ChartLine}} /></app.Icon>
        <app.Title>Reports</app.Title>
        <app.Description>See the numbers of the month.</app.Description>
        <Badge @variant="secondary" class="mt-1">Coming soon</Badge>
      </group.App>
    </launcher.Group>
  </AppLauncher>
</template>

export default AppLauncherDemo
