import type { TOC } from '@ember/component/template-only'
import type { ShellModel } from '../routes/shell.ts'

// One of the guide's shells, in place of the dashboard the application template draws.
const Shell: TOC<{ Args: { model: ShellModel } }> = <template>
  {{#if @model.component}}
    <@model.component />
  {{else}}
    <main class="flex min-h-svh items-center justify-center p-6">
      <p role="alert" data-demo-shell-missing={{@model.name}}>
        The guide has no shell named “{{@model.name}}”.
      </p>
    </main>
  {{/if}}
</template>

export default Shell
