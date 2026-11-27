---
name: writing-typescript
description: Shaun's JavaScript and TypeScript style guide — functional, immutable, small composable modules. Use whenever writing, editing, refactoring, or reviewing .js, .jsx, .ts, or .tsx code. Project-level conventions (a repo's CLAUDE.md, lint config, or established patterns) take precedence where they conflict.
---

# Writing TypeScript

Code should be built from small, pure, well-named functions composed together. The goal is code that is easy to test, easy to reuse, and easy to read without tracing state changes.

When a repo's existing conventions or lint rules conflict with this guide, follow the repo and mention the conflict if it matters.

## Functional style

### Small pure functions
Prefer functions that take inputs, return outputs, and do nothing else. They can be tested without setup and composed without surprises. Push side effects (I/O, DOM, logging, network, time, randomness) to the edges and keep the core logic pure.

If a function does several things, split it into named steps.

```ts
// Avoid: fetching, transforming, and formatting tangled together
async function showActiveUsers() {
  const res = await fetch('/api/users');
  const users = await res.json();
  const result = [];
  for (const u of users) {
    if (u.active) result.push(`${u.first} ${u.last}`);
  }
  console.log(result.join('\n'));
}

// Prefer: pure steps, side effects at the edge
const isActive = (user: User): boolean => user.active;
const toFullName = (user: User): string => `${user.first} ${user.last}`;
const activeUserNames = (users: readonly User[]): string[] =>
  users.filter(isActive).map(toFullName);

async function showActiveUsers() {
  const users = await fetchUsers();
  console.log(activeUserNames(users).join('\n'));
}
```

### Immutability
Do not mutate objects or arrays. Return new values instead. Use spread, `map`, `filter`, `toSorted`, `toReversed`, `with`, and `structuredClone` rather than `push`, `splice`, `sort`, direct property assignment, or `delete`. Mark parameters and properties `readonly` where it helps communicate intent.

```ts
// Avoid
function addTag(post: Post, tag: string) {
  post.tags.push(tag);
  return post;
}

// Prefer
const addTag = (post: Post, tag: string): Post => ({
  ...post,
  tags: [...post.tags, tag],
});
```

### `const` by default, never `var`
Use `const` for every binding. Use `let` only when reassignment is genuinely needed and can't be expressed as an expression. Never use `var`.

```ts
// Avoid
let label;
if (count === 0) label = 'none';
else if (count === 1) label = 'one';
else label = 'many';

// Prefer
const label = count === 0 ? 'none' : count === 1 ? 'one' : 'many';
// or, when branches grow, a small function
const labelFor = (count: number): string => { /* ... */ };
```

### Array methods over loops
Prefer `map`, `filter`, `reduce`, `flatMap`, `some`, `every`, and `find` over `for` / `while` loops. Use `reduce` when it stays readable. If a `reduce` becomes hard to follow, split it into smaller transformations or a named reducer function.

```ts
// Avoid
const totals: Record<string, number> = {};
for (const order of orders) {
  totals[order.customerId] = (totals[order.customerId] ?? 0) + order.amount;
}

// Prefer
const addOrderToTotals = (
  totals: Readonly<Record<string, number>>,
  order: Order,
): Record<string, number> => ({
  ...totals,
  [order.customerId]: (totals[order.customerId] ?? 0) + order.amount,
});

const totalsByCustomer = orders.reduce(addOrderToTotals, {});
```

### Composition and higher-order functions
Build behaviour by combining small functions. Use higher-order functions to share patterns such as predicates, mappers, validators, and wrappers instead of duplicating logic.

```ts
const not = <T>(predicate: (value: T) => boolean) => (value: T) => !predicate(value);
const byProperty = <T, K extends keyof T>(key: K, expected: T[K]) => (item: T) => item[key] === expected;

const inactiveUsers = users.filter(not(isActive));
const admins = users.filter(byProperty('role', 'admin'));
```

### Escape hatches
"Where possible" means exactly that. Mutation or loops are fine when:
- a measured hot path needs it (keep the mutation local to the function and don't let it leak),
- you need early exit with `await` in sequence (`for...of` with `await` is clearer than a reduce over promises),
- a library API requires it.

When you take an escape hatch, keep it contained and add a short comment saying why.

## Types

### `interface` over `type`
Use `interface` for object shapes. Use `type` only for what interfaces can't express: unions, intersections of non-object types, mapped and conditional types, tuples, and function type aliases.

```ts
// Prefer
interface User {
  readonly id: string;
  readonly name: string;
}

// Fine: interface can't express this
type Result<T> = { ok: true; value: T } | { ok: false; error: Error };
```

### `as const` objects over `enum`
Never use `enum`. Use an `as const` object and derive the union type from it.

```ts
// Avoid
enum Status { Active = 'active', Archived = 'archived' }

// Prefer
export const Status = {
  Active: 'active',
  Archived: 'archived',
} as const;

export type Status = (typeof Status)[keyof typeof Status];
```

## Documentation

Every exported function gets a JSDoc comment: one line on what it does, plus `@param` and `@returns` when they add information beyond the types. Add `@example` for utilities whose usage isn't obvious. Don't repeat what the type signature already says.

```ts
/**
 * Groups items into a record keyed by the result of `getKey`.
 *
 * @param getKey - Derives the group key for each item.
 * @returns A function that groups an array of items.
 * @example
 * groupBy((user: User) => user.role)(users) // { admin: [...], member: [...] }
 */
export const groupBy = <T, K extends PropertyKey>(getKey: (item: T) => K) =>
  (items: readonly T[]): Record<K, T[]> => { /* ... */ };
```

Non-exported helpers don't need JSDoc if their name and types make them clear.

## Naming

Prefer descriptive names over terse ones. A name should say what a value is or what a function does, without needing to read the implementation.

- `activeUserCount`, not `cnt` or `n`
- `isEligibleForDiscount`, not `check`
- `formatInvoiceDate`, not `fmt`
- Booleans read as questions: `isLoading`, `hasErrors`, `canSubmit`
- Functions start with verbs: `parseConfig`, `toFullName`, `buildQuery`

Single letters are fine only in tiny, conventional scopes such as `(a, b) => a - b` in a sort comparator.

## Modules and file organization

### Small modules
Keep modules small and focused on one idea. Extract reusable logic into utility modules that export small, composable functions.

### Keep code close to where it's used
Put code next to its only consumer. Don't create shared utilities speculatively.

Promote code when its usage grows:
1. Used by one module: keep it in that file, or in a sibling file in the same directory.
2. Used by modules in sibling directories: move it to the nearest common parent directory.
3. Used across unrelated areas of the app: move it to the project's shared utilities location.

```
features/
  billing/
    invoice-list.ts
    format-invoice-date.ts   ← only billing uses it, so it lives here
  reports/
    ...
shared/
  format-currency.ts         ← promoted once billing and reports both needed it
```

When you promote code, move it rather than copying it, and update the imports.
