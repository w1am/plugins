# Effects

An Effect keeps a component in step with something React doesn't control: the network, the DOM, a browser API, or a widget from another library. If nothing like that is involved, there's a simpler way to write it.

## Choosing Where Code Goes

Ask what makes the code run:

| Cause | Where it goes |
| --- | --- |
| Props or state changed, and a value follows from them | Calculate it while rendering |
| The user did something | The event handler |
| A different record is shown, and state should start over | A `key` |
| An outside store changed | `useSyncExternalStore` |
| The app started | Module code in the entry point |
| The component is on screen, and an outside system must match it | An Effect |

## Derived Values

❌ DO NOT store a value in state if you can work it out from props or other state. An Effect that fills it in renders once with the old value, then again with the new one.

```jsx
// 🔴 Avoid
const [total, setTotal] = useState(0);
useEffect(() => {
  setTotal(lines.reduce((sum, line) => sum + line.amount, 0));
}, [lines]);

// ✅ Good
const total = lines.reduce((sum, line) => sum + line.amount, 0);
```

✔️ DO wrap the calculation in `useMemo` only when you've measured that it's slow, and React Compiler isn't already caching it.

```jsx
const matches = useMemo(() => searchInvoices(invoices, query), [invoices, query]);
```

Time it with `console.time` in a production build, on hardware like your users have. Less than a millisecond isn't worth caching. `useMemo` speeds up later renders, never the first.

## Resetting State

✔️ DO pass a `key` when all of a component's state belongs to one record. A new key gives you a fresh component, including everything nested in it.

```jsx
// 🔴 Avoid: shows the old note first, and misses nested state
function NoteEditor({ invoiceId }) {
  const [note, setNote] = useState('');
  useEffect(() => setNote(''), [invoiceId]);
  // ...
}

// ✅ Good
function InvoiceNotes({ invoiceId }) {
  return <NoteEditor key={invoiceId} invoiceId={invoiceId} />;
}
```

✔️ DO store an ID instead of an object when a selection must survive new data, and look the object up while rendering.

```jsx
// ✅ Good: falls back to null if the invoice is gone
const [selectedId, setSelectedId] = useState(null);
const selected = invoices.find(invoice => invoice.id === selectedId) ?? null;
```

❌ AVOID calling a setter while rendering to adjust state after a prop changes. When neither option above fits, it still beats an Effect. Compare with the previous value first so that it can't loop, and only set the component's own state.

```jsx
const [previousStatus, setPreviousStatus] = useState(status);
if (status !== previousStatus) {
  setPreviousStatus(status);
  setPageNumber(1);
}
```

## User Actions

❌ DO NOT set state in a handler so that an Effect can react to it. By the time the Effect runs, what the user did is lost, and it may run again when they didn't do anything.

```jsx
// 🔴 Avoid: the message shows again each time a sent invoice is opened
useEffect(() => {
  if (invoice.isSent) showToast('Invoice sent');
}, [invoice]);

// ✅ Good
async function handleSend() {
  await sendInvoice(invoice.id);
  showToast('Invoice sent');
}
```

✔️ DO move steps that several handlers share into a function that each one calls.

✔️ DO keep an Effect for something caused by the component appearing, such as recording a page view. In development, Strict Mode runs it twice.

## Chained Updates

❌ DO NOT let one Effect set state that triggers another Effect. Each link adds a render, and restoring old state, as undo does, sets off the chain again.

✔️ DO calculate what you can while rendering, and set everything else in the handler.

```jsx
// ✅ Good: one event, one render
const isComplete = stepIndex === steps.length;

function handleAnswer(answer) {
  const nextAnswers = [...answers, answer];
  setAnswers(nextAnswers);
  if (nextAnswers.length === steps[stepIndex].questionCount) {
    setAnswers([]);
    setStepIndex(stepIndex + 1);
  }
}
```

A state variable keeps its old value until the next render, even after you call its setter. Put the next value in a variable, like `nextAnswers` above, when you need it right away.

A chain is fine when each step loads data that depends on the one before, such as a list of cities for the chosen country.

## Parents and Children

❌ DO NOT tell a parent about a change from an Effect. Call its handler in the same event that sets your own state, so that React does both in one render.

```jsx
// 🔴 Avoid
useEffect(() => onExpandedChange(isExpanded), [isExpanded, onExpandedChange]);

// ✅ Good
function handleHeaderClick() {
  const nextIsExpanded = !isExpanded;
  setIsExpanded(nextIsExpanded);
  onExpandedChange(nextIsExpanded);
}
```

✔️ CONSIDER dropping the child's state and taking the value as a prop when both must always agree.

❌ DO NOT load data in a child and hand it up through an Effect. Load it in the parent and pass it down, so that a wrong value can be traced in one direction.

## Starting the App

❌ DO NOT rely on an empty dependency array to run something once. Strict Mode runs the Effect twice in development, and any component can mount again.

✔️ DO run startup code in the entry point, before the first render. Keep it out of other modules, where importing a file would trigger it.

```jsx
// main.jsx
restoreSession();
createRoot(document.getElementById('root')).render(<App />);
```

✔️ CONSIDER a module-level flag when the work has to happen inside a component.

```jsx
let hasRestoredSession = false;

function App() {
  useEffect(() => {
    if (hasRestoredSession) return;
    hasRestoredSession = true;
    restoreSession();
  }, []);
  // ...
}
```

## Outside Stores

✔️ DO read a changing value that lives outside React with `useSyncExternalStore`, not with an Effect and state.

```jsx
const darkModeQuery = '(prefers-color-scheme: dark)';

// Defined outside the component, so React doesn't resubscribe on every render
function subscribe(onChange) {
  const media = window.matchMedia(darkModeQuery);
  media.addEventListener('change', onChange);
  return () => media.removeEventListener('change', onChange);
}

function usePrefersDarkMode() {
  return useSyncExternalStore(
    subscribe,
    () => window.matchMedia(darkModeQuery).matches,
    () => false // on the server
  );
}
```

## Loading Data

✔️ DO use your framework's data loading, or a data library, when you have one. They handle caching, server rendering, and requests that would otherwise wait for each other.

✔️ DO ignore outdated responses when you load in an Effect. Requests can finish out of order, so an older one could replace the newest result.

```jsx
function useInvoice(invoiceId) {
  const [result, setResult] = useState({ status: 'loading' });

  useEffect(() => {
    let isCurrent = true;
    setResult({ status: 'loading' });

    fetchInvoice(invoiceId).then(
      invoice => isCurrent && setResult({ status: 'ready', invoice }),
      error => isCurrent && setResult({ status: 'failed', error })
    );

    return () => {
      isCurrent = false;
    };
  }, [invoiceId]);

  return result;
}
```

✔️ DO keep the Effect inside a Hook named for its purpose, like this one. Components stay easy to read, and you can change how loading works in one place.
