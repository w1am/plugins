---
name: csharp-design-guidelines
description: C# design guidelines. Use when reading or editing any .cs file.
paths:
  - "**/*.cs"
---

Ruthlessly align all C# code with the .NET Framework Design Guidelines.

Before you write or review C#, read each reference below that covers what you're changing, and only those.

## Naming

- [Capitalization](references/capitalization-conventions.md): casing, acronyms, and compound words
- [General naming](references/general-naming-conventions.md): word choice, abbreviations, and new versions of an API
- [Assemblies](references/names-of-assemblies-and-dlls.md): naming a project or DLL
- [Namespaces](references/names-of-namespaces.md): naming a namespace, or a type name that clashes
- [Types](references/names-of-classes-structs-and-interfaces.md): naming a class, struct, interface, enum, or type parameter
- [Members](references/names-of-type-members.md): naming a method, property, event, or field
- [Parameters](references/naming-parameters.md): naming a parameter
- [Resources](references/naming-resources.md): naming a `.resx` key

## Types

- [Class or struct](references/choosing-between-class-and-struct.md): choosing between the two
- [Abstract classes](references/abstract-class.md): constructors on an abstract class
- [Static classes](references/static-class.md): adding a static class
- [Interfaces](references/interface.md): adding or changing an interface
- [Structs](references/struct.md): writing a struct
- [Enums](references/enum.md): enum values, zero, and flags
- [Nested types](references/nested-types.md): putting a type inside another

## Members

- [Overloads](references/member-overloading.md): overloads and default arguments
- [Properties](references/property.md): setters, indexers, and change notifications
- [Constructors](references/constructor.md): constructors, static constructors, and factory methods
- [Events](references/event.md): raising events and writing handlers
- [Fields](references/field.md): constants and read-only fields
- [Extension methods](references/extension-methods.md): when to write one and which namespace it goes in
- [Operators](references/operator-overloads.md): operator overloads and conversions
- [Parameters](references/parameter-design.md): parameter types, booleans or enums, validation, `out`, `ref`, and `params`

## Extensibility

- [Unsealed classes](references/unsealed-classes.md): leaving a class open to inherit from
- [Protected members](references/protected-members.md): exposing members to subclasses
- [Callbacks](references/events-and-callbacks.md): taking a delegate or offering an event
- [Virtual members](references/virtual-members.md): making a member virtual
- [Abstractions](references/abstractions-abstract-types-and-interfaces.md): choosing between an abstract class and an interface
- [Base classes](references/base-classes-for-implementing-abstractions.md): writing a base class
- [Sealing](references/sealing.md): sealing a class or member

## Exceptions

- [Throwing](references/exception-throwing.md): when to throw and what to document
- [Standard exceptions](references/using-standard-exception-types.md): choosing which exception to throw or catch
- [Performance](references/exceptions-and-performance.md): `Try` methods and failures that are common

## Usage

- [Arrays](references/arrays.md): exposing an array
- [Attributes](references/attributes.md): writing a custom attribute
- [Collections](references/guidelines-for-collections.md): taking, returning, or writing a collection
- [Serialization](references/serialization.md): types that are serialized
- [XML](references/system-xml-usage.md): exposing XML data
- [Equality](references/equality-operators.md): overloading `==` and `!=`

## Patterns

- [Dependency properties](references/dependency-properties.md): WPF properties
- [Dispose](references/dispose-pattern.md): `IDisposable` and finalizers
