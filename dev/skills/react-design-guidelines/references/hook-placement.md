# Hook Placement

React matches each Hook to its stored state by call order. Every render must call the same Hooks in the same order.

## Where to Call Hooks

✔️ DO call Hooks only from a function component or another Hook.

✔️ DO call them at the top level of the function, above every early `return`.

❌ DO NOT call a Hook from any of these:

- a condition or a loop
- code after a conditional `return`
- an event handler or any other nested function
- a callback passed to `useMemo`, `useReducer`, or `useEffect`
- a `try`, `catch`, or `finally` block
- a class component
- a regular function that isn't a Hook

✔️ DO turn on `eslint-plugin-react-hooks`, which reports these mistakes.

## Fixing a Misplaced Hook

✔️ DO move the condition below or inside the Hook.

```jsx
// 🔴 Avoid: skipped when there's no invoice
function InvoicePanel({ invoice }) {
  if (!invoice) return null;
  const [isOpen, setIsOpen] = useState(false);
  // ...
}

// ✅ Good: always called
function InvoicePanel({ invoice }) {
  const [isOpen, setIsOpen] = useState(false);
  if (!invoice) return null;
  // ...
}
```

✔️ DO give each list item its own component when each one needs a Hook.

```jsx
// 🔴 Avoid: a Hook in a loop
function InvoiceList({ ids }) {
  return ids.map(id => {
    const invoice = useInvoice(id);
    return <li key={id}>{invoice.title}</li>;
  });
}

// ✅ Good: one Hook call per component
function InvoiceList({ ids }) {
  return ids.map(id => <InvoiceItem key={id} id={id} />);
}

function InvoiceItem({ id }) {
  const invoice = useInvoice(id);
  return <li>{invoice.title}</li>;
}
```

✔️ DO read the value at the top level when a handler or callback needs it, then use the variable inside.

```jsx
function ExportButton({ invoice }) {
  const locale = useContext(LocaleContext);

  function handleClick() {
    exportInvoice(invoice, locale);
  }
  // ...
}
```
