# Specifiers and Attributes in Verse

> Source: https://dev.epicgames.com/documentation/en-us/fortnite/specifiers-and-attributes-in-verse

## Overview

**Specifiers** describe behavior related to semantics in Verse, using angle bracket syntax: `<specifier>`. **Attributes** describe behavior used outside the Verse language, using at-sign syntax: `@attribute`.

---

## Effect Specifiers

Effect specifiers can be applied after `()` in function definitions or to the `class` keyword.

| Specifier | Description | Example |
|-----------|-------------|---------|
| **no_rollback** | Default effect; actions cannot be undone and function cannot be used in failure context | `name():type = codeblock` |
| **transacts** | Combination of `<allocates>`, `<reads>`, and `<writes>`; mutually exclusive with those individual specifiers | `name()<transacts> : type = codeblock` |
| **allocates** | Function may instantiate objects in memory; effects undone on failure | `name()<allocates> : type = codeblock` |
| **reads** | Method may read from mutable state | `name()<reads> : type = codeblock` |
| **writes** | Method may write to mutable state; effects undone on failure | `name()<writes> : type = codeblock` |
| **computes** | Promise to return same output for any given input; cannot be combined with `<transacts>`, `<reads>`, `<writes>`, or `<allocates>` | `name()<computes>` |
| **converges** | Guarantees no side effects and function completes without infinite recursion; native-only | `name()<converges> : type = codeblock` |
| **decides** | Function can fail; mutually exclusive with `<suspends>` | `name()<decides><transacts> : type = codeblock` |
| **suspends** | Function is async; mutually exclusive with `<decides>` | `name()<suspends> : type = codeblock` |

**Note:** "In all cases, calling a function that has a specific effect will require the caller to have that effect as well."

---

## Access Specifiers

Access specifiers can be applied to member identifiers or the `var` keyword.

### Example: Dual Access Control

```verse
var<protected> MyInteger<public>:int = 2
```

This allows public read access while restricting writes to the class and subtypes.

| Specifier | Description | Usage |
|-----------|-------------|-------|
| **public** | Universally accessible | module, class, interface, struct, enum, method, data |
| **protected** | Accessible only by current class and subtypes | class, interface, struct, functions within class, enum, non-module method, data |
| **private** | Accessible only in current scope | class, interface, struct, functions within class, enum, non-module method, data |
| **internal** | Accessible only in current module (default) | module, class, interface, struct, enum, method, data |
| **scoped** | Accessible in current scope and enclosing scopes | module, class, interface, functions, struct, enum, non-module method, data |

### Scoped Example

```verse
ModuleA<public> := module:
    ModuleB<public> := module:
        class_b1 := class{}
        class_b2<scoped{ModuleA}> := class {}
```

---

## Class Specifiers

| Specifier | Description | Example |
|-----------|-------------|---------|
| **abstract** | Cannot instantiate; intended as superclass with partial implementation | `pet := class<abstract>(): Speak() : void` |
| **castable** | Type is dynamically castable; backward compatibility restriction: cannot be added/removed after publication | `my_castable_type := class<castable>(my_base) {}` |
| **concrete** | Can construct with empty archetype; all fields must have default values | `cat := class<concrete>(): Name : string = "Cat"` |
| **unique** | Each instance has unique identity; instances compared by identity not field values | `X := unique_class{Field := 1} X = X` |
| **final** | Cannot create subclass; fields/methods cannot be overridden | `cat := class<final>():` |
| **final_super** | Class always derives from parent directly; limits Scene Graph component instances to zero or one per entity | `my_final_class := class<final_super>(component) {}` |

### Unique Class Example

```verse
unique_class := class<unique>:
    Field : int

Main()<decides> : void =
    X := unique_class{Field := 1}
    X = X # X is equal to itself
    Y := unique_class{Field := 1}
    X <> Y # X and Y are unique and not equal
```

---

## Persistence Specifier

The `<persistable>` specifier allows custom types (class, enum, struct) to persist across game sessions when used in module-scoped `weak_map` variables.

---

## Open and Closed Specifiers

For enums only. Determine how enum definitions can be changed after publication.

| Specifier | Description | Example |
|-----------|-------------|---------|
| **open** | Can add/reorder enum values or change to closed; useful when values may increase | `my_enum := enum<open>{Value1, Value2, Value3}` |
| **closed** | Default; values expected to remain constant | `my_enum := enum{Value1, Value2, Value3}` |

---

## Implementation Specifiers

(Read-only; visible when examining UEFN APIs)

| Specifier | Description | Example |
|-----------|-------------|---------|
| **native** | Implemented in C++; appears on class, interface, enum, method, data | `GetCreativeObjectsWithTag<native><public>(Tags:tag)<transacts>:[]creative_object_interface` |
| **native_callable** | Instance method is native and callable by C++ code; doesn't propagate to subclasses | `OnEnd<native_callable><public>():void = external {}` |

---

## Attributes

Attributes describe behavior outside the Verse language, using `@` syntax.

| Attribute | Description | Example |
|-----------|-------------|---------|
| **@editable** | Exposed property changeable in UEFN without code modification | `@editable Platform : color_changing_tiles_device = color_changing_tiles_device{}` |
| **@editable_text_box** | Editable string displayed as text box; supports MultiLine and MaxLength properties | `@editable_text_box: MultiLine := true MaxLength := 32` |
| **@editable_slider** | Float slider with Categories, ToolTip, Min/Max values | `@editable_slider(float): Categories := array{FloatsCategory}` |
| **@editable_number** | Number with minimum/maximum; supports ToolTip and Categories | `@editable_number(int): ToolTip := EditableIntTip` |
| **@editable_vector_slider** | Vector slider with component modification; supports ShowPreserveRatio | `@editable_vector_slider(float): ShowPreserveRatio := true` |
| **@editable_vector_number** | Vector number (vector2, vector2i, vector3); supports ratio preservation | `@editable_vector_number(float): ShowPreserveRatio := true` |
| **@editable_container** | Editable container (currently arrays only); supports reordering | `@editable_container: AllowDragReorder := true` |
