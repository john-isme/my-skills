---
name: component-map
description: For shared components. Find repeated raw UI blocks (e.g. `<button style=...>`, card/input/modal markup copied across files), group them into reusable components, and register them in a component map so the next UI change reuses them instead of writing new markup. Use before writing UI and after creating a component.
---

# Component Map

Goal: fewer duplicated UI blocks. Every repeated piece of markup becomes one registered component, and new UI is built from the registry first.

Registry file: `docs/component-map.md` (reuse an existing one if present).

## Scope: shared components

- Applies to **shared** components: UI used by 2+ features/pages/apps. Find the shared location first (e.g. `components/shared`, `components/common`, `components/ui`, `packages/ui` in a monorepo); if none exists, propose one and confirm before creating it.
- Extracted components go into that shared location, exported from its index (`components/shared/index.ts`) so they import from one path.
- A block used by only one feature stays local to that feature. Promote it to shared (move + register) when a second feature needs it.
- Shared components stay generic: no feature-specific data fetching, store access, or business rules inside them; pass data and callbacks in via props.

## 1. Find repeated UI blocks

- Grep for raw elements with inline styling or long class lists: `<button`, `<input`, `<select`, `<a ` styled as buttons, `<div` used as card/badge/modal/row, `style={{`, repeated `className="..."` strings.
- Group blocks that look and behave the same (same tag + same or near-same styles/classes + same handlers pattern). Count occurrences and list `file:line` for each.
- Copies across 2+ features: extract into a shared component (3+ copies: must-extract). Copies inside one feature only: extract a local component in that feature, not a shared one.

## 2. Group into a reusable component

- Check the registry and the existing component folder first; extend an existing component (new `variant`/`size` prop) before making a new one.
- Extract the common markup and styles into one component. Turn the differences between copies into props (`variant`, `size`, `icon`, `disabled`, `onClick`, `children`); pass everything else through (`...rest`).
- Keep styling in one place (the component), not repeated at call sites. Reuse the project's existing tokens/theme/CSS approach.
- Replace the copies with the component and check they render the same (screenshots, story, or existing tests).

## 3. Register it

Add an entry per component:

```md
### Button — `src/components/shared/Button.tsx`
Purpose: primary/secondary/ghost action button.
Props: variant: 'primary' | 'secondary' | 'ghost'; size: 'sm' | 'md'; icon?; disabled?; ...button props
Replaces: raw `<button style={{...}}>` blocks
Example: <Button variant="primary" onClick={save}>Save</Button>
Used in: src/pages/Settings.tsx, src/features/cart/Checkout.tsx
```

Group entries by kind: `Primitives` (Button, Input, Badge, Icon), `Layout` (Card, Stack, Grid, Modal), `Composite` (feature-level blocks). Keep a `Not yet extracted` list of known duplicates with their `file:line`s.

## 4. Reuse next time

- Before writing any UI, look up the registry. If a registered component fits, use it; never write a raw `<button style=...>` (or similar) when a registered component exists.
- If it almost fits, add a prop or variant to it instead of copying its markup.
- Create a new component only when nothing fits, then register it in the same change.

## Keep it current

Update the registry whenever a component is added, renamed, moved, gets new props, or is deleted. Remove entries whose paths no longer exist.
