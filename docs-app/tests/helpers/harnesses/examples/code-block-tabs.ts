/** Each tab's file: its tab's label, the block's title, and its first line. */
export const FILES = {
  route: ['route.ts', 'app/api/chat/route.ts', 'import { streamText } from "ai"'],
  chat: ['chat.tsx', 'components/chat.tsx', '"use client"'],
  env: ['.env.local', '.env.local', 'AI_GATEWAY_API_KEY=your-api-key'],
} as const
