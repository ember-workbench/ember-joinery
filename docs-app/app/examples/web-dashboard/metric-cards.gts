import type { TOC } from '@ember/component/template-only'
import { Badge, Card } from '@ember-joinery/ember'
import type { Metric } from './data.ts'

/** The metrics: one column on a phone, two from `sm`, four from `xl`. */
const MetricCards: TOC<{ Args: { metrics: Metric[] } }> = <template>
  <div class="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
    {{#each @metrics as |metric|}}
      <Card as |c|>
        <c.Header>
          <c.Description>{{metric.label}}</c.Description>
          <c.Title class="text-2xl font-semibold tabular-nums">{{metric.value}}</c.Title>
          <c.Action>
            <Badge @variant="outline">{{metric.change}}</Badge>
          </c.Action>
        </c.Header>
        <c.Footer class="text-sm text-muted-foreground">{{metric.note}}</c.Footer>
      </Card>
    {{/each}}
  </div>
</template>

export default MetricCards
