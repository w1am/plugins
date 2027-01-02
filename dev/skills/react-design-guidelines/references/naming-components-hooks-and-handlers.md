# Naming Components, Hooks, and Handlers

## Components

✔️ DO start a component name with a capital letter. JSX treats `<invoiceRow />` as an HTML tag, and `<InvoiceRow />` as your component.

## Hooks

✔️ DO name a Hook `use` plus a capitalized word, such as `useCartTotal`. The prefix tells readers and the linter that state or Effects may be inside.

❌ DO NOT give the `use` prefix to a function that calls no Hooks. A plain function can be called anywhere, and the prefix hides that.

```js
// 🔴 Avoid: no Hook inside
function useCurrency(amount) {
  return `$${amount.toFixed(2)}`;
}

// ✅ Good
function formatCurrency(amount) {
  return `$${amount.toFixed(2)}`;
}
```

✔️ DO name a Hook after what it gives the component, so its inputs and result can be guessed: `useInvoice(invoiceId)`, `useUnsavedChangesWarning(isDirty)`.

✔️ DO use the vocabulary of the outside system when the Hook wraps one: `useResizeObserver(ref)`, `useWebSocket(url)`.

❌ DO NOT name a Hook after when it runs, such as `useOnMount`, `useDidUpdate`, or `useRunOnce`. These are `useEffect` in disguise. They hide the purpose and stop the linter from checking dependencies.

✔️ CONSIDER leaving the code in the component when no good name comes to mind. That usually means the logic isn't separate yet.

## Event Handlers

✔️ DO name a handler function `handle` plus the event: `handleSubmit`, `handleRowClick`.

✔️ DO name a handler prop `on` plus a capitalized word: `onSubmit`, `onRowClick`.

✔️ DO name a handler prop after what it means to the app when the component has more than one action, or more than one way to trigger it.

```jsx
// ✅ Good: still right if archiving moves to a swipe or a shortcut
<InvoiceActions onArchive={handleArchive} onSendReminder={handleSendReminder} />
```

## Props

✔️ DO start a prop with `initial` or `default` when the component only reads its first value. Callers then know that later changes do nothing.

```jsx
function QuantityPicker({ initialQuantity }) {
  const [quantity, setQuantity] = useState(initialQuantity);
  // ...
}
```
