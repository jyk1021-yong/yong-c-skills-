---
name: openui
description: Use when building AI-generated UI, where a model's answer is rendered as live components (charts, tables, forms, cards) instead of plain text. Covers OpenUI Lang, defining a component library, generating the system prompt, and rendering streamed output in React. Trigger for "generative UI", "OpenUI", "AI 답변을 UI로", "모델 출력을 컴포넌트로 그리기".
---

# OpenUI

OpenUI is a generative UI framework. The model writes a compact language called OpenUI Lang, and the app renders it with components you define. The source is `github.com/thesysdev/openui` (MIT). This skill is a usage guide written from that README; check the repo for the current API before relying on details.

## When to use

- The app should show model answers as UI (a chart, a table, a form), not only as text.
- The React app needs streamed rendering as tokens arrive.

## Packages

| Need | Install |
|---|---|
| React rendering with your own components | `npm install @openuidev/react-lang` |
| Prebuilt chat UI and primitives | `npm install @openuidev/react-ui` |
| Framework-agnostic parsing and prompt on the server | `npm install @openuidev/lang-core` |
| LangChain or LangGraph agent | `npm install @openuidev/langchain` |
| Scaffold a new app | `npx @openuidev/cli@latest create` |
| Print a system prompt from a library file | `npx @openuidev/cli@latest generate ./src/library.ts` |

Peer dependencies for `react-lang`: React 19 or later, and Zod 4 (`import { z } from "zod/v4"`).

## Steps

1. **Define components** with `defineComponent({ name, description, props: z.object({...}), component })`. Write a clear `description` and `.describe()` on each prop, because the model reads them.
2. **Build a library** with `createLibrary({ components: [...], root: "<Name>" })`.
3. **Generate the system prompt** with `library.prompt({ preamble, additionalRules, examples })` and send it to the model on the server side.
4. **Render the stream** with `<Renderer response={...} library={library} isStreaming={...} onAction onError />` on the client.
5. **Parse on the server** when needed with `createParser` or `createStreamingParser` from `react-lang`, or `lang-core` in a non-React backend.

## Rules

- Keep the component set small. Only the components in the library can be generated, so a smaller set gives the model fewer ways to go wrong.
- Validate inputs through the Zod schema. Do not trust raw model output.
- Never put API keys in the component code or the prompt. Use environment variables on the server.
- The `openui create` and `deploy` commands and the cloud observability package are optional. The core rendering works without them.

## Quick check

Playground: `https://www.openui.com/playground` generates UI live with the default library, which is a good way to see OpenUI Lang output before building.
