# Verse Glossary

> Source: [Epic Developer Community - Verse Glossary](https://dev.epicgames.com/documentation/en-us/fortnite/verse-glossary)
>
> Comprehensive reference for Verse programming language terminology, designed for both experienced programmers and newcomers.

---

## A

**abstract class**
When a class or a class method has the `abstract` specifier, you cannot create an instance of the class. Intended as a base class with partially implemented members.

**abstraction**
A programming principle where unnecessary details are hidden from a user where the user doesn't need to understand the hidden complexities. Example: using a vending machine without understanding internal mechanics.

**access level**
The permissions needed to access a member. These are specified using a specifier on the member.

**access specifier**
Defines access levels for class members:
- **public**: Unrestricted access
- **internal**: Limited to current module (default)
- **protected**: Limited to current class and subclasses
- **private**: Limited to current class only

**additive effect**
An additive effect is an effect that can be added to an exclusive effect. Includes `suspends` and `decides`.

**agent**
An agent can represent either a player or a non-player character (NPC).

**algorithm**
A sequence of instructions written to solve a problem or accomplish a task. Similar to a recipe for solving computational problems.

**alternate integers**
See hexadecimal.

**API**
An acronym for Application Programming Interface. These are libraries that are generally grouped into sets of callable functions, types, and data structures that allow users to access and interact with Unreal and Fortnite systems.

**archetype**
An archetype is an instance of a class that is fully defined with values for its fields in a class.

**archetype instantiation**
The process of creating an archetype. Differs from constructors which can execute additional logic.

**argument**
The value assigned to a parameter in a function signature mapped from a function call.

**assignment expression**
In Verse, an assignment expression stores a value at a mutable location, such as when initializing a variable or changing the value of a variable.

**async**
An async expression has the possibility of taking time to evaluate, but doesn't necessarily have to. May complete in current or later simulation update. Contrasts with immediate expressions.

**async context**
The scope for where an async expression such as a coroutine call is permitted.

**atomic**
A single, complete unit of code that either executes completely or fails completely, without interruption or observation from other code. Cannot be interrupted.

---

## B

**base class**
A class from which other classes are derived. Also called parent class or superclass.

**base-16**
Hexadecimal; a numbering system that uses 16 symbols, instead of the more familiar 10 symbols in base-10.

**bidirectional**
Functioning in two directions.

**bind**
In Verse, to bind is to create a connection between two or more programming objects for a specified amount of time. Associates functions with events; connects variables to values.

**block expression**
A block expression is a way to group expressions as a single expression or to nest a code block. Behaves similarly to code blocks.

**body**
A block with its own scope that defines the sub-expressions of a language element, such as a function body or a loop body.

**Boolean**
See Boolean logic.

**Boolean logic**
A system of logic where the value expressed is either true or false, and which is often used to determine flow control in programming languages. Named after mathematician George Boole. In Verse, represented as `logic` type through failable expressions.

**bound**
For Verse: a variable that has had a bind performed on it. All Verse variables are bound immediately after definition.

**braces**
See brackets.

**brackets**
Brackets are used in Verse to specify different kinds of information in the code. Verse uses four sets of brackets:
- `()` Parentheses: parameters, arguments, grouping, tuples, subclasses
- `[]` Square brackets: failable calls, array/map type specifiers, indexing
- `{}` Curly brackets: archetype instantiation, code blocks, string interpolation
- `<>` Angle brackets: identifier and function specifiers

**branch expression**
A `branch` expression starts a block of one or more async subexpressions. Any expression that follows is executed immediately.

**break**
An expression that "breaks out" of the current loop and executes the next expression after the loop expression.

**bug**
An error in a computer program that causes it to produce an incorrect or unexpected result. Occurs at runtime, unlike compiler errors which occur at compile time.

**built-in**
Something that is built-in is something you can use directly within the language and its standard libraries.

**built-in type**
A built-in type cannot be broken down further, unlike a composite type.

---

## C

**C++**
A popular programming language used in many different applications, especially game engines such as Unreal Engine.

**cache**
A way to store data so that it can be accessed more quickly.

**call graph**
A list of the methods in a call stack, with information about each call, such as execution time, time stamps, and the identifier for the function.

**call stack**
The call stack is what a program uses to keep track of calls -- which functions are running, which have finished, and which are still to come.

**caller**
An expression that makes a call.

**canceled**
The state of a task that was stopped before completion.

**case expression**
A case expression can control the flow of a program from a list of options.

**Ceil**
A math operation that rounds a rational value up to the closest integer. Compare to Floor.

**changelist**
A way of tracking changes to a file in Perforce between local files that are stored on your computer and files that are submitted to the server and merged with the source files for the project. Also called a CL.

**char**
A data type that stores a single character.

**character encoding**
Character encoding is the mapping between a text character and data that the computer can understand, called a code point.

**CI/CD**
CI/CD is continuous integration and either continuous delivery or continuous deployment. Bridges development and application through automation.

**code**
Code, sometimes called source code, is the instructions written by a programmer that tells a software program how to operate. Must be compiled for computer execution.

**code block**
A block, or code block, is a group of expressions that introduces a new body of code. Three formatting options exist:

*Spaced format:*
```verse
if (test-arg-block):
    expression1
    expression2
```

*Multi-line braced format:*
```verse
if (test-arg-block) {
    expression1
    expression2
}
```

*Single-line braced format:*
```verse
if (test-arg-block) {expression1; expression2}
```

**code comment**
See comment.

**code point**
A value in the Unicode code space for character encoding.

**code sample**
A standalone program, module, or class that demonstrates one or more concepts, classes, functions, or some other aspect of a programming language.

**code snippet**
A snippet is some code, often short, that's usually meant to showcase or implement a specific concept. Not full programs; can be copy-pasted into code blocks.

**code unit**
The minimal bit combination that can represent a unit of encoded text. UTF-8 uses 8-bit code units.

**coercion**
The conversion of a value into different data type. Type conversions can be implicitly or explicitly made.

**comment**
A comment written by the programmer that explains something about the code or the programmer's reason for how something is programmed.

Single-line comments begin with `#`:
```verse
# A single line is commented this way.
```

Multi-line block comments use `<#` and `#>`:
```verse
<# Multi-line comment
content here #>
```

**commit**
In version control: recording code changes. In Verse: when code effects of a failable expression are made permanent after that expression succeeds.

**common type**
Common types are types that are built in and used frequently. Includes `any`, `comparable`, `float`, `int`, `logic`, `rational`, `string`.

**comparison expression**
In Verse, comparison expressions are when you compare two things using one of the inequality operators: `<`, `>`, `<=`, `>=`, `<>`.

**compile**
To convert programs from a human-readable language into computer-executable instructions.

**compile time**
When source code is converted into machine instructions. Compare to runtime.

**compiler**
Software that converts human-readable program instructions into computer-executable instructions, this is sometimes referred to as the parser.

**compiler error**
A compiler error is caused by incorrect code use detected by the Verse compiler at compile time. Compare with runtime bugs.

**completed**
The state of a task that ran through to completion.

**component**
In UEFN: self-contained rendering tile or element providing data/behavior to entities. Components have editable properties (physical or logical) and default transform specifications.

In Verse: function or group of related functions that can be reused.

**composite type**
A composite data type, sometimes called compound or aggregate, is any type that can be made up of fields or elements (usually named) of primitive types or other composite types. Includes struct, class, enum, interface, module.

**computes**
This effect indicates that a function returns the same output when repeatedly presented with the same input.

**concatenate**
See concatenation.

**concatenation**
Concatenation is when a string is appended (added) to another string. Use `+` operator.

**concrete class**
A class with a `concrete` specifier is a way to construct an instance of the class with an empty archetype, meaning that all fields for the class must be defined with an initial value.

**concurrent**
Multiple computations that execute in the same effective period of time are concurrent. May overlap logical updates even if spread over physical time.

**condition**
A condition is something that the program can check is true or false. Evaluates to true or false result.

**conditional**
An expression that evaluates a condition and executes instructions based on the result of the condition. Example: `if` expression.

**constant**
A constant is a location where a value is stored, and its value cannot change during the runtime of the program.

Basic syntax:
```verse
PlayerSpeed : float = 2.0
```

Constants always have assigned values; declaration and initialization are separate concepts. Compare to variables.

**constrained**
When an expression is constrained, it has set limits.

**container**
In UEFN: a class that contains properties that can be applied to multiple objects.

In Verse: way of organizing data in code.

**container type**
You can store multiple values together by using a container type such as array, map, tuple, and option.

**context**
The code scope that defines the lifetime of various language elements and constraints. Usually range between code block begin and end.

**context switch**
A context switch is the process of storing the state of a process or thread so that it can be restored and resume execution at a later point, then restoring a different, previously saved, state.

**contract with the genie**
Writing code is sometimes compared to making a contract with the genie in the sense that a program will follow your instructions exactly, even when the result is not exactly what you're expecting.

**converges**
The "smallest" effect set. It's code that is guaranteed to yield a value in a finite amount of time without diverging.

**coroutine**
A routine with a durational lifespan that either performs work over time or waits for various events and states to occur, or a combination of both. Synonymous with async function.

---

## D

**data**
Generally, data refers to the values used in an expression.

**data member**
See member.

**data type**
See type.

**debugger**
A tool used for debugging, where you can see the program state at each execution step.

**debugging**
The process of identifying and resolving errors in your code.

**decides**
An effect that indicates that the function can fail, and that calling this function is a failable expression. Must have `transacts` effect; actions can be rolled back on failure.

**decision expression**
Decision expressions use the operators `not`, `and`, and `or` to give you control over the success and failure decision flow.

**declaration**
A declaration is an expression where an identifier is introduced, along with its type. May or may not be implemented or have value assigned.

Example:
```verse
var PlayerSpeed : float = 2.0
```

Last part `= 2.0` is initialization, separate from declaration.

**declare**
You declare a variable or a function by specifying its identifier and type. Compare to initialize.

**decorate**
When writing code, to decorate means to wrap one piece of code with another.

**define**
See definition.

**definition**
A definition is when an identifier is implemented or has a value assigned, such as a function definition or a class definition. Compare to declaration.

**dependency**
Dependency is where a module depends on other modules for some functionality.

**deterministic**
A deterministic system is one where the same initial state or input will always produce the same results.

**deterministic destruction**
Deterministic destruction, found in some programming languages, is when objects are destroyed when a program exits their scope.

**developer**
Someone who uses Fortnite tools to author (develop) an island in Fortnite, especially when using UEFN.

**device**
Devices are objects in Fortnite that perform specific tasks intended to control gameplay. Different from props; used for player interactions. In Verse: basic building block for constructing game mechanics.

**digest**
An automatically-generated listing of all public symbols, such as modules, functions, classes, that the Verse compiler has processed. It also includes comments.

**dispatch**
To dispatch is to send something somewhere. In Verse: send function calls or dispatch events to listeners.

**diverge**
A program's execution is said to diverge if it does not terminate (end) as expected. Opposite of converge.

**doc**
A generic note field that you'll find on classes and functions (but not function parameters) that contains helpful information about what the element it describes does or how to use it.

**domain**
Domain is the set of inputs accepted by a particular parameter. More encompassing than type.

**dynamic typing**
In a dynamically-typed programming language, variables and expressions do not have assigned types. Cannot verify until runtime. Compare to strongly-typed.

---

## E

**editable**
An attribute you can add to code to expose properties in UEFN.

Example:
```verse
@editable
PropertyName : type = DefaultValue
```

Specific example:
```verse
expose_properties := class(creative_device):
    @editable
    GreetingMessage : string = "Hello, stranger"
```

**effect**
An effect is a category of behavior that a function can exhibit.

Example showing `decides` and `transacts` effects:
```verse
IsCriticalHealth(Health : float)<decides><transacts> : void =
    ((Health > 0.0) && (Health <= 30.0))
```

**effect hierarchy**
Effects have hierarchical ordering:
1. `transacts`
2. `varies`
3. `computes`
4. `converges`

Higher-level effects include properties of effects below them.

**element**
A single part in a larger group. Example: individual items in an array.

**empty block**
A code block that contains zero (no) expressions is an empty block. Generally used as placeholders.

**empty string**
A string containing no characters `""` is called an empty string.

**equality expression**
In Verse, equality expressions are when you compare if two things are equal using the `=` operator.

**escape character**
The Verse escape character is the backslash (`\`), which creates an escape sequence within a string literal. Used for preset characters like `{}` rendered as `\{\}`.

**evaluate**
To evaluate is to execute an expression to produce a value.

**exclusive effect**
A few effects are considered to be exclusive effects to which additive effects can be added, but that cannot be used with other exclusive effects. Includes `computes`, `varies`, `transacts`.

**execute**
To run a program.

**execution**
The process of a computer interpreting a program and performing the instructions from that program.

**expose**
A property is exposed in UEFN by assigning it the editable attribute in Verse code. Allows direct editing in UEFN interface.

**expression**
An expression is the smallest unit of code (a combination of values and functions) that has a result when evaluated.

Example:
```verse
if (a > 5):
    "Big!"
else
    "Small!"
```

In Verse, everything is an expression, from literals to function calls or control flow.

---

## F

**f**
See float.

**fail**
In Verse, any code the user writes cannot fail, by default. Uses `<decides>` for functions returning values or failing.

**failable expression**
A failable expression is an expression that can either succeed and produce a value, or fail and return no value. Examples: array indexing with invalid index, comparison operators.

**failure context**
A failure context is a context where it is allowable to execute expressions that could fail. Context defines handling if expression fails.

**field**
See member.

**final**
A specifier that can only be used on classes and members of classes:
- Class: cannot create subclass
- Field: cannot override in subclass
- Method: cannot override in subclass

**fire-and-forget**
Fire-and-forget refers to an expression where you don't care when it completes, or whether it completes successfully. Extremely rare usage.

**floating point number**
A term used in various programming languages to define a variable with a fractional value, or a number that contains a decimal point, such as 0.5, or 1.0.

**Floor**
A math operation that rounds a rational value down to the closest integer. Compare to Ceil.

**for expression**
A `for` expression, sometimes called a for loop, is the same as a loop expression, except that `for` expressions are constrained, which means that the number of iterations is known before the `for` loop is executed.

**frame**
A frame is one fully rendered image (such as on a computer monitor or TV) representing a simulation at a given point in time. Often synonymous with simulation update/tick.

**function (code)**
A function (also called a routine) is reusable code that provides instructions for performing an action, or creating an output based on input.

Basic syntax:
```verse
name() : type = codeblock
```

Three key parts: unique name, result type, actions when called.

**function call**
An expression that evaluates (known as calling or invoking) a function. Two forms: `FunctionName()` and `FunctionName[]` (for functions with `decides` effect).

**function signature**
The function signature declares the function name (identifier), and the input (parameters) and output (result), of the function. May include specifiers.

**functional logic programming**
The combination of functional and logic programming paradigms into a single language.

**functional programming**
A type of declarative programming that focuses on the use of functions. Aims to reduce side effects. Example: Haskell.

**future**
A task that has started to execute but has suspended without canceling. It is future because it will complete at some point in the future.

---

## G

**game loop**
A game loop is code that runs repeatedly (loops) to respond to input -- usually the player interacting with their controller or mouse -- to update game state, and provide output that shows the player they affected the game state.

**game state**
The state of a game or other simulation. It's made up of all data values that describe a system.

**gameboard**
The surface on which a game is played. Video game levels can be split into areas/zones with different shapes or terrains.

**generator**
A generator produces a sequence of values, one at a time, and gives the value in the sequence a name.

**group**
The action of enclosing an expression in `()`. This explicitly specifies the order of evaluation. Improves code readability.

---

## H

**handler**
A handler is the function that is called to respond to a bound event. Example: function bound to button's InteractedWithEvent.

**hard-coded**
Hard-coded data is written directly into code instead of assigning the data to a variable. Less flexible but sometimes appropriate.

**hexadecimal**
In Verse, you can use the hexadecimal (base-16) numeral system to represent integers, instead of the decimal numeral system that uses base-10. Uses digits 0-9 and letters A-F. Example: `0x7F` equals 127.

**hierarchical**
Having clear levels or hierarchies of rank, importance, or control. Common in parent/child or superclass/subclass relationships.

---

## I

**IDE**
An integrated development environment (IDE) is a software that provides a user interface for creating and debugging programs.

**identifier**
An identifier is the name given to things in a program, such as variables or functions, to uniquely identify them.

**if expression**
With the `if` expression, you can make decisions that change the flow of the program. Uses success and failure to drive decisions.

**immediate**
An immediate expression evaluates with no delay, meaning that the evaluation will complete within the current simulation update.

**immutable**
After an object has been created, its state cannot be modified. Compare to mutable.

**imperative programming**
A paradigm where the program explicitly describes how a program executes, step by step. Example: C language.

**index**
An index represents the positions of items in a sequence by numerical representation. Uses zero-based counting (first position is 0).

**infer**
Type inference occurs when type is not explicitly specified. Example: `MyConstant := 0` infers `int` type.

**infinite loop**
A loop block that will repeat forever.

**infinite recursion**
Infinite recursion happens when a function calls itself directly or indirectly, resulting in the function attempting to call itself forever and never terminating.

**infix**
A format for an operator where there are two operands and the operator is between the operands.

**inheritance**
In Verse, you can create a class that extends another class's definition by adding or modifying the fields and methods of the other class. Called subclassing or inheritance.

**initialize**
To create a variable, specify its identifier and type, which is called declaring a variable, and assign a value to the variable, which is called initializing.

**instance**
Think of an instance as a unique copy of an asset. The original asset determines the default properties of any new instance you create.

In Verse: an instance is created by specifying its identifier and type (declaration) and assigning a value (initialization).

**instantiate**
To create an instance of something.

**integer**
An integer is a whole number (not a fractional number) that can be positive, negative, or zero.

**integer overflow**
An integer overflow happens when an attempt is made to store a value that is too large for the values defined for the integer type.

**internal class**
A class that's marked `epic_internal`, which means that you cannot create your own instance of the class. You can only use the APIs to access an internal object.

**interpolation**
The blending of new values that lie between known values.

**interpreter**
A program that analyzes and executes a program line by line.

**invocation time**
The time it takes for an expression to be evaluated. Immediate invocation takes effectively no time; async may be immediate or latent.

**invoke**
See call.

**is-a relationship**
The relationship between a parent class and a child class is called an "is-a relationship". The child class in an is-a relationship inherits from the parent class.

**iterate**
To run code for each element in a sequence.

---

## K

**key-value pair**
When a key is associated with a value, together they are a key-value pair. You can look up the value by using the key.

**keyword**
Keywords are reserved words that have a special meaning to the compiler. Examples of keywords are `for` and `class`. Keywords cannot be used as identifiers.

---

## L

**lifespan**
See lifetime.

**lifetime**
The time between an object's creation and its destruction. Synonymous with lifespan.

**linked list**
A linear data structure where each element stores a reference to the next element in the list.

**linked list node**
Each element in a linked list is called a node. A node is a container that holds some data and a reference to the next node in the list.

**literal**
A fixed value in the Verse programming language, such as a number or a character. Example: `1` is an integer literal.

**local**
Refers to a constant or variable inside of a code block. These can't be used outside of the code block where they were created.

**locale**
In programming, a locale is a set of parameters that defines a user's language, region, and other aspects of the user interface. In Verse, sets context for message localization.

**logic programming**
A programming paradigm that uses Boolean logic to control how facts and rules about the problems within the system are represented or expressed.

---

## M

**math expression**
In Verse, a math expression is an expression that uses one of the following operators: `+`, `-`, `*` or `/`.

**member**
A named variable or function that is a sub-part of a composite data structure (such as a Verse class, structure, interface or module). Member variables called fields; member functions called methods.

**message**
A `message` in Verse is a type that can contain locale-independent text. When you initialize a `message` variable with a `string` value, that string is the default text and language for the message.

**metaverse environment**
A persistent and globally consistent, real-time, 3D world with a runtime environment that executes concurrent, complex, interdependent user-written code with millions of simultaneously connected users.

**method**
A method is a function attached to a class and can only be called on an instance of that class.

**module**
A Verse module is an atomic unit of code that can be redistributed and depended upon, and can evolve over time without breaking dependencies. You can import a module into your Verse file to use code definitions from other Verse files.

**mutable**
This refers to an object state that can still be modified after creation. In Verse, mutability is only possible with pointers. Compare to immutable.

**mutex**
A mutex is a synchronization primitive that grants exclusive access to a shared resource using only one thread.

**mutual exclusion**
When more than one process accesses the same segment of code, that segment is called the critical section. Mutual exclusion is a way to ensure that no two processes can access a critical section at the same time.

---

## N

**NaN**
A value that represents Not a Number.

**native**
"native" indicates that the definition details of an element are implemented in C++. Can auto-generate C++ definitions. Used on class, interface, enum, method, and data.

**native_callable**
Indicates that an instance method is both native (implemented in C++) and can be called by other C++ code. Doesn't propagate to subclasses.

**nested**
When code is nested, one block of code is contained within another block of code that performs a broader function.

**no-rollback**
This effect indicates that a function's mutable data reads and writes cannot be undone, meaning the function cannot be invoked in a failure context.

**node**
In UEFN: a fundamental unit within a graph-based system that represents a specific function, operation, or data point. In node graphs: sound sources, effects, mixers, outputs.

In Verse: see linked list node.

---

## O

**object**
In UEFN: another word for asset.

In Verse: an instance of a class is an object. An instance has the same behaviors defined by its class type but with real values. Terms instance and object are synonymous.

**object-oriented programming**
Object-oriented programming (OOP) is a programming paradigm that relies on the concept of classes and objects.

**open world language**
A language in which interdependent modules written by many different users and organizations can evolve over time without breaking interface compatibility and persistent data compatibility.

**operand**
The quantity on which an operation is done. Example: in `1 + 2`, `+` is operator; `1` and `2` are operands.

**operation**
An action carried out by a program to accomplish a specific task. Four basic groups: input, process, output, storage.

**operator**
A symbol that represents an action or process. Example: `+` in `1 + 2`.

**operator precedence**
This refers to the built-in order of evaluation when combining operators in Verse. Example: `1 + 2 * 3` evaluates as `1 + 6`, not `3 * 3`, due to multiplication precedence. Can be overridden by grouping.

**order of evaluation**
Refers to the operator precedence -- the order in which certain operations should be performed in an expression.

**overload**
Overloading a function or operator means the same function name or operator symbol can have different parameters.

**override**
In Verse, you can override fields from a superclass and assign initial values.

Example:
```verse
tank := class(player_character):
    StartingShields<override> : int = 100
    MaxShields<override> : int = 200
    AllowOvershield<override> : logic = true
    DamageReduction : int = 50
    CreateTankPlayerCharacter() : tank =
    return tank{}
```

---

## P

**paradigm**
A typical pattern or model for something. In programming, a paradigm is a way that a programming language is organized. Four major paradigms: Imperative, Logic, Functional, Object-oriented. Languages can be multi-paradigm like Verse.

**parallel**
Multiple computations that execute in the same physical time period, such as on separate processors, are parallel.

**parameter**
An input variable that includes a domain such as a type, and an optional default value that's defined in a function signature, which is then used in the body of the function. Compare to argument.

**parametric type**
A type that can take a parameter.

**parse**
To parse, in computer science, is where a string of commands -- usually a program -- is separated into more easily processed components, which are analyzed for correct syntax then attached to tags that define each component.

**parser**
A program for parsing code.

**path**
Verse paths provide a global namespace for identifying things, and borrow from the idea of web domains. These paths are persistent, unique, and discoverable by any Verse programmer.

**Perforce**
Perforce (P4) is a software tool that provides revision control (also known as source code control or version control), which is a way to track and manage changes to software code.

**persistence**
When player data is saved from a session and reloaded into the next session for that game, this is called persistence.

**ping pong**
To reverse direction back and forth.

**PingPong animation mode**
To reverse the direction of an animation when the final keyframe is reached, and to play again in the opposite direction.

**playspace**
A Verse API module that you can use to get an array of players or teams, or the team for a particular player. It also lets you subscribe to player-added and player-removed events.

**pointer**
A pointer is a way to reference a mutable "box" that can hold a specified value type. With a pointer, you can change the specific value in that box. Compare to value.

**pointer variable**
A pointer variable points to a memory location where a value is stored. After you create a pointer variable, you can't change the memory location of the pointer variable, but you can change the value stored at that memory location.

**polling**
Polling refers to actively sampling the status of an external device by a client program as a synchronous activity. Used in input/output (I/O).

**polymorphic**
Polymorphic comes from poly-, meaning many, and -morph, meaning form. Polymorphic behavior occurs when a variable can have different values under different conditions.

**postfix**
A format for an operator where there is only one operand and the operator is after the operand.

**precedence**
The order in which certain operations need to be performed in an expression.

**predicate**
In Verse, a predicate is something that either succeeds or fails.

**preemption**
Temporarily interrupting an executing task with the intention of resuming it at a later time is called preemption. Usually done by external scheduler.

**prefix**
A format for an operator where there is only one operand and the operator is before the operand.

**primitive type**
A primitive is any type that is not created from other types. This means that a primitive is not a composite, and cannot be broken down further. Examples: `void`, `logic`, `int`, `float`, `rational`, `char`. Compare to container type.

---

## R

**race expression**
The `race` expression runs a block of two or more async expressions concurrently. When the fastest expression completes, it "wins the race" and any remaining expressions are canceled.

**range**
The range expression contains all the numbers in a specified range, and can only be used in specific expressions.

**rational**
The rational type is used as the result of integer division.

**recursion**
When a function calls itself, either directly or indirectly.

**refactor**
To restructure code without changing its external behavior, typically to improve readability, reduce complexity, or improve performance.

**reference**
A reference is an alias or pointer to an existing value.

**return**
An expression that immediately exits the current function and optionally provides a value.

**rollback**
The undoing of effects when a failable expression fails within a failure context.

**runtime**
The time during which a program is executing.

**rush expression**
A `rush` expression runs two or more async expressions concurrently. When the fastest completes, execution continues while remaining expressions keep running.

---

## S

**scope**
The region of code where a variable or identifier is accessible.

**session**
A single instance of a Fortnite island running at a given time.

**set**
The keyword used to assign a new value to a variable in Verse.

**simulation update**
When a new frame is shown. The game loop processes one simulation update at a time.

**spawn expression**
The `spawn` expression starts one async function invocation in any context, then immediately executes following expressions.

**specifier**
Specifiers describe additional behavior related to language semantics, using angle bracket syntax (`<` and `>`).

**speculative execution**
In failure contexts, code can be tried without committing effects. If the expression succeeds, effects are committed. If it fails, effects are rolled back.

**string**
The string type represents non-numerical values like words, names, sentences, and other collections of characters.

**strongly-typed**
A programming language where a type is assigned to every identifier, preventing type-related runtime errors.

**struct**
A struct is a way to group several related variables together. A value type (not a reference type).

**subclass**
A class that extends the definition of another class by adding or modifying the fields and methods of the other class.

**subtype**
A type that is a specialization of another type (the supertype).

**superclass**
See base class.

**supertype**
A type from which other types are derived.

**suspends**
An effect specifier indicating that a function is async. Creates async context for function body. Mutually exclusive with `decides`.

**sync expression**
The `sync` expression runs multiple async expressions concurrently and waits for all of them to complete before proceeding.

---

## T

**task**
An object representing an async function that started executing but suspended to allow another task to complete. Can check async expression status and cancel expressions.

**transacts**
An effect that combines `allocates`, `reads`, and `writes`. Cannot be combined with these individual specifiers.

**tuple**
A tuple is a container where you can group two or more expressions of mixed types and access the elements by their position.

**type**
A classification identifying which operations can be performed on values of that category.

**type inference**
When the compiler determines the type of an identifier without explicit type annotation.

---

## V

**value**
Data stored at a location. Compare to pointer.

**var**
The keyword used to declare a mutable variable in Verse.

**variable**
A variable is a location where a value is stored, and its value can change during the runtime of the program.

**varies**
An effect that indicates the function may produce different results for the same input.

**void**
The void type can only be used as a return type of a function and indicates that the result of the function is not useful.

---

## W

**weak_map**
A container type used for module-scoped variables. Uses `weak_map(session, t)` for global variables or `weak_map(player, t)` for persistent player data.
