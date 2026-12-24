/** The steps of the flow, in order. Each title is the step's heading. */
export const STEPS = [
  { id: 'workspace', title: 'Name your workspace', lead: 'Your team sees this name.' },
  { id: 'invite', title: 'Invite your team', lead: 'Each person gets an email with a link.' },
  { id: 'plan', title: 'Pick a plan', lead: 'You can change the plan at any time.' },
  { id: 'done', title: 'You are all set', lead: 'This is what Fernbank makes for you.' },
] as const

export type PlanId = 'starter' | 'team' | 'business'

export const PLANS: { id: PlanId; name: string; price: string; description: string }[] = [
  { id: 'starter', name: 'Starter', price: 'Free', description: 'Three people and one project.' },
  { id: 'team', name: 'Team', price: '$16 a seat', description: 'All projects, and guests.' },
  {
    id: 'business',
    name: 'Business',
    price: '$28 a seat',
    description: 'Single sign-on and an audit log.',
  },
]
