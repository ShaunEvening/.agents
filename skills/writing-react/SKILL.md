---
name: writing-react
description: Shaun's React style guide — small composable presentational components built with `children`, and custom hooks only when they actually use React hooks. Use whenever writing, editing, refactoring, or reviewing React components or hooks (.jsx, .tsx). Layers on top of writing-typescript. Project-level conventions (a repo's CLAUDE.md, lint config, or established patterns) take precedence where they conflict.
---

# Writing React

Components should be small, presentational, and composed together through `children`. Logic that doesn't need React belongs in plain functions, not hooks.

This guide layers on top of the `writing-typescript` skill; everything there still applies. When a repo's existing conventions or lint rules conflict with this guide, follow the repo and mention the conflict if it matters.

## Components

### Small presentational components
Keep each component focused on one piece of UI. A presentational component takes props and renders markup; it doesn't fetch data or own business logic. Keep data loading and state in a small number of container components (or route-level components) near the top, and pass plain values down.

If a component renders several distinct regions, split each region into its own named component.

```tsx
// Avoid: one component that fetches, decides, and renders everything
function InvoicePage({ invoiceId }: InvoicePageProps) {
  const { data: invoice } = useInvoice(invoiceId);
  if (!invoice) return <Spinner />;
  return (
    <div className="invoice">
      <div className="invoice-header">
        <h1>{invoice.number}</h1>
        <span className={invoice.isPaid ? 'paid' : 'unpaid'}>
          {invoice.isPaid ? 'Paid' : 'Unpaid'}
        </span>
      </div>
      <table>{/* ...line items... */}</table>
    </div>
  );
}

// Prefer: a container that owns the data, composed from presentational pieces
function InvoicePage({ invoiceId }: InvoicePageProps) {
  const { data: invoice } = useInvoice(invoiceId);
  if (!invoice) return <Spinner />;
  return (
    <InvoiceLayout>
      <InvoiceHeader number={invoice.number} isPaid={invoice.isPaid} />
      <LineItemTable items={invoice.lineItems} />
    </InvoiceLayout>
  );
}
```

### Compose with `children`
Use `children` to let a component wrap content it doesn't need to know about. This keeps components generic, avoids prop drilling, and lets the parent decide what goes inside.

Prefer `children` (or a few named slot props that take `ReactNode`) over configuration props that the component uses to build its own content.

```tsx
// Avoid: the card decides how to render its own content from config props
<Card title="Billing" icon="dollar" actionLabel="Edit" onAction={openEditor} />

// Prefer: the card is a frame, and the parent composes what goes in it
<Card>
  <CardHeader>
    <Icon name="dollar" />
    <CardTitle>Billing</CardTitle>
  </CardHeader>
  <Button onClick={openEditor}>Edit</Button>
</Card>
```

Composing through `children` also avoids prop drilling: a parent that has the data can render the deep child directly instead of threading props through intermediate components.

```tsx
// Avoid: Sidebar only takes `user` so it can pass it to UserMenu
<Sidebar user={user} />

// Prefer: Sidebar renders whatever it's given
<Sidebar>
  <UserMenu user={user} />
</Sidebar>
```

### Avoid render props
Don't write components that take a function to render their content (`render={...}` or function-as-children). They make the tree harder to read and couple the parent to the child's internals. Reach for, in order:

1. `children` or `ReactNode` slot props, when the parent already has what it needs to render.
2. A custom hook, when the parent needs state or behaviour the child would otherwise own. The parent calls the hook and renders plain components with the result.
3. Context, for compound components that need to share state with their parts (`<Tabs>`, `<Tabs.List>`, `<Tabs.Panel>`).

```tsx
// Avoid: render prop to expose the toggle state
<Toggle render={({ isOn, toggle }) => (
  <Switch checked={isOn} onChange={toggle} />
)} />

// Prefer: a hook that owns the state, and a plain component
const { isOn, toggle } = useToggle();
<Switch checked={isOn} onChange={toggle} />
```

Render props are acceptable only when a library API requires them (for example, a virtualized list's row renderer) or when the child genuinely produces per-item data the parent can't get any other way. Keep the render function small and delegate to a named component.

## Hooks

### A custom hook must use React hooks
Only write a `use*` function when it calls at least one React hook (`useState`, `useEffect`, `useReducer`, `useRef`, `useContext`, `useMemo`, `useCallback`, `useSyncExternalStore`, or another custom hook). If it doesn't, it's a plain function: name it without the `use` prefix and put it in a utility module.

```tsx
// Avoid: a "hook" that is just a calculation
function useInvoiceTotal(items: readonly LineItem[]) {
  return items.reduce((total, item) => total + item.amount * item.quantity, 0);
}

// Prefer: a plain function in a utility file, called directly in the component
// invoice-total.ts
export const invoiceTotal = (items: readonly LineItem[]): number =>
  items.reduce((total, item) => total + item.amount * item.quantity, 0);

// In the component
const total = invoiceTotal(invoice.lineItems);
```

Plain functions are easier to test (no `renderHook`), can be called anywhere (loops, conditions, outside components), and make it obvious that no state or effects are involved.

### Keep custom hooks few
Even when logic does use React hooks, don't extract a custom hook by default. Leave hook calls inline in the component unless the hook:

- is reused by more than one component, or
- combines several hooks into one coherent piece of behaviour that is clearer with a name (for example, `useDebouncedValue`).

When you do write a custom hook, keep it thin: put the pure logic in plain functions and have the hook only wire them to React state and effects.

```tsx
// Pure logic lives in a utility module
export const nextSortState = (current: SortState, column: string): SortState =>
  current.column === column
    ? { column, direction: current.direction === 'asc' ? 'desc' : 'asc' }
    : { column, direction: 'asc' };

// The hook only connects it to React
export function useSortState(initial: SortState) {
  const [sort, setSort] = useState(initial);
  const sortBy = (column: string) => setSort((current) => nextSortState(current, column));
  return { sort, sortBy };
}
```

Utility functions and hooks follow the placement rules in `writing-typescript`: keep them next to their only consumer, and promote them only as usage grows.
