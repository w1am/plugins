# Calling Components and Hooks

## Components

❌ DO NOT call a component as a function. Render it with JSX.

```jsx
// 🔴 Avoid
<Card>{InvoiceSummary({ invoice })}</Card>

// ✅ Good
<Card><InvoiceSummary invoice={invoice} /></Card>
```

A direct call pastes the component's body into its caller. Its Hooks then belong to the caller, so calling it in a condition or loop breaks Hook order. React also can't:

- keep state for it separately, or reset that state when a different component takes its place
- skip it when nothing it uses changed
- pause between components to keep the page responsive
- show it in developer tools

✔️ DO use a lowercase name and a plain call for a helper that returns JSX but uses no Hooks and isn't a component, such as `renderCell(value)`.

## Hooks

A reader should be able to tell what a component does from its own source. That only works when each Hook is a fixed function, called by name.

❌ DO NOT build a Hook at run time, such as by wrapping one in another function. Write a named Hook that does both jobs.

```jsx
// 🔴 Avoid
function InvoicePage({ id }) {
  const useCachedInvoice = withCache(useInvoice);
  const invoice = useCachedInvoice(id);
  // ...
}

// ✅ Good
function useCachedInvoice(id) {
  const cache = useContext(CacheContext);
  const invoice = useInvoice(id);
  return cache.get(id) ?? invoice;
}
```

❌ DO NOT pass a Hook as a prop or an argument, or store one in an object to pick from later. Call it where its result is used, or pass the result.

```jsx
// 🔴 Avoid
<TotalBadge useTotal={useInvoiceTotal} />

// ✅ Good
function TotalBadge({ invoiceId }) {
  const total = useInvoiceTotal(invoiceId);
  // ...
}
```

✔️ DO put a choice between behaviors inside the Hook, as an argument it reads.

❌ AVOID swapping Hooks to make a component testable. Fake the server's responses instead, or cover it with an end-to-end test.
