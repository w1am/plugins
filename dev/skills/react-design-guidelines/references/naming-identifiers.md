# Naming Identifiers

## Casing

| Casing | Use for |
| --- | --- |
| `PascalCase` | components, classes, interfaces, type aliases, enums, decorators, type parameters |
| `camelCase` | variables, parameters, functions, methods, properties, import namespaces |
| `UPPER_SNAKE_CASE` | module-level constants and enum members |

✔️ DO capitalize only the first letter of an acronym: `parseJsonBody`, `orderId`, `ApiClient`. Names the platform already defines, such as `innerHTML`, keep their spelling.

✔️ DO use `UPPER_SNAKE_CASE` only for a value created once per program and never changed. A `const` inside a function is `camelCase`.

```ts
const MAX_UPLOAD_BYTES = 5_000_000;

function splitUpload(file: File) {
  const chunkCount = Math.ceil(file.size / MAX_UPLOAD_BYTES);
  // ...
}
```

✔️ CONSIDER a single capital letter for a type parameter whose role is obvious, such as `T` in `Page<T>`. Otherwise give it a word.

## Word Choice

✔️ DO pick names that someone new to the codebase understands without asking.

❌ DO NOT shorten a word by dropping letters, or use initials only your team knows.

| Instead of | Write |
| --- | --- |
| `invTot` | `invoiceTotal` |
| `usrMsg` | `userMessage` |
| `d` | `daysUntilDue` |
| `shpAddr` | `shippingAddress` |

Abbreviations everyone knows, such as `url`, `id`, and `html`, are fine.

## Decoration

The type system already records what a thing is. Use the name to say what it's for.

❌ DO NOT encode the type, visibility, or optionality in a name: no `strTitle`, `_cache`, `opt_limit`, or `IInvoice`.

✔️ DO name an interface that sits beside a class after its purpose, such as `InvoiceRow` for the database shape of `Invoice`.

❌ AVOID `$` in a name unless a library you use expects it.

## Unused Values

✔️ DO prefix a name with `_` only when the syntax forces you to declare a value you don't use. Keep a word after it so the reader knows what was skipped.

```ts
const [_header, ...rows] = parseCsv(text);
```

❌ DO NOT declare an unused parameter at the end of a list. Leave it out.

```ts
// 🔴 Avoid
invoices.map((invoice, _index) => invoice.total);

// ✅ Good
invoices.map(invoice => invoice.total);
```

❌ DO NOT end a name with `_`.

## Names You Don't Control

✔️ DO copy the spelling of an outside contract, such as `created_at` in an API response.

✔️ DO keep the casing of the original when you alias it locally.
