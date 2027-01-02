# Purity

React may render a component several times, pause partway, or throw the result away. Rendering must be safe to repeat: the same props, state, and context give the same output, and nothing outside changes.

Code in the body of a component or Hook runs while rendering, and so do callbacks passed to `useMemo` and `useState`. Event handlers and Effects run outside it.

## Repeatable Output

❌ DO NOT read a value that changes between calls while rendering, such as `Date.now()`, `new Date()`, or `Math.random()`.

✔️ DO create it in an event handler when a user action needs it, in a `useState` initializer when it's needed once, or in an Effect when it must stay current.

```jsx
// 🔴 Avoid: a new id on every render
function NewInvoice() {
  const draftId = crypto.randomUUID();
  // ...
}

// ✅ Good: one id for as long as the component is on screen
function NewInvoice() {
  const [draftId] = useState(() => crypto.randomUUID());
  // ...
}
```

```jsx
// ✅ Good: the clock lives in an Effect
function useNow(intervalMs) {
  const [now, setNow] = useState(() => Date.now());

  useEffect(() => {
    const timer = setInterval(() => setNow(Date.now()), intervalMs);
    return () => clearInterval(timer);
  }, [intervalMs]);

  return now;
}
```

## Side Effects

❌ DO NOT send a request, write to storage, touch the DOM, start a timer, or change a module variable while rendering.

✔️ DO put a side effect in the event handler that causes it. Use an Effect only when no event does.

```jsx
// 🔴 Avoid
function InvoicePage({ invoice }) {
  localStorage.setItem('lastInvoice', invoice.id);
  // ...
}

// ✅ Good
function InvoicePage({ invoice }) {
  useEffect(() => {
    localStorage.setItem('lastInvoice', invoice.id);
  }, [invoice.id]);
  // ...
}
```

✔️ CONSIDER one-time setup while rendering only if repeating it does nothing and no other component can notice, such as filling a private cache.

## Changing Values

✔️ DO feel free to change an array or object that the same render created. Nothing else has seen it yet.

```jsx
// ✅ Good: `groups` is new on every render
function InvoiceGroups({ invoices }) {
  const groups = {};
  for (const invoice of invoices) {
    (groups[invoice.status] ??= []).push(invoice);
  }
  // ...
}
```

If `groups` were declared outside the component, each render would add the same invoices again.

❌ DO NOT change props. Build a new value.

```jsx
// 🔴 Avoid: also reorders the parent's array
const sorted = invoices.sort(byDueDate);

// ✅ Good
const sorted = [...invoices].sort(byDueDate);
```

❌ DO NOT change state in place. React only re-renders when the setter gets a new value.

```jsx
// 🔴 Avoid: the screen doesn't update
function handleAdd(line) {
  lines.push(line);
  setLines(lines);
}

// ✅ Good
function handleAdd(line) {
  setLines([...lines, line]);
}
```

❌ DO NOT change what you passed to a Hook, or what a Hook returned. The Hook may have cached a result based on that object, and would keep returning the old one.

```jsx
// 🔴 Avoid: `filters` is the same object, so the cached result is reused
const firstPage = useInvoiceSearch(filters);
filters.status = 'paid';

// ✅ Good
const paidFilters = { ...filters, status: 'paid' };
const paidInvoices = useInvoiceSearch(paidFilters);
```

❌ DO NOT change a value after using it in JSX. React may have read it already, or may read it later. Finish it first, or make a second one.

```jsx
// 🔴 Avoid
const columns = ['date', 'total'];
const summary = <Table columns={columns} />;
columns.push('status');
const details = <Table columns={columns} />;

// ✅ Good
const summaryColumns = ['date', 'total'];
const detailColumns = [...summaryColumns, 'status'];
```
