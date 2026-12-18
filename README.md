# Memory Scroll

This addon provides Ember modifiers and components that help you avoiding losing
the user's scroll positions unexpectedly as they navigate through the app.

### Installation

```sh
pnpm add --save-dev memory-scroll
```

# Modifiers

## memoryScroll

Example:

```glimmer-ts
import memoryScroll from "memory-scroll/modifiers/memory-scroll";

<template>
  <div {{memoryScroll key="my-fancy-pane"}}>
    {{#each items as |item|}}
      <a href={{item.url}}>{{item.name}}</a>
    {{/each}}
  </div>
</template>
```

`memoryScroll` does just two things: when its about to be
destroyed it saves its element's scroll position into a Service (which
is Ember's standard way to maintain long-lived application state). And
when it's just been rendered, it looks in the service to see if it
should set its scroll position.

The `key` attribute is mandatory and it determines what constitutes
"the same" element that should share memory. The simplest usage is
to use a constant string ID. A more advanced usage is to use part of
your model data so the memory is context-dependent, like:

```hbs
<div {{memoryScroll key=(concat "person-detail/" model.id) }}>
```

## rememberDocumentScroll

If instead you want to remember the scroll position of the document itself, you can use:

```glimmer-ts
import rememberDocumentScroll from "memory-scroll/modifiers/remember-document-scroll";

<template><div {{rememberDocumentScroll key=model.id}} /></template>
```

Its key works the same way as `memoryScroll`, but it reads and writes `document.documentElement.scrollTop()`.

## rememberPaneScroll

If the element that scrolls outlives the content you want to remember the position for, put this on the content instead:

```glimmer-ts
import rememberPaneScroll from "memory-scroll/modifiers/remember-pane-scroll";

<template>
  {{#if this.results.isReady}}
    <div {{rememberPaneScroll key=this.resultsKey}}>
      {{#each this.results.data as |item|}}
        <a href={{item.url}}>{{item.name}}</a>
      {{/each}}
    </div>
  {{/if}}
</template>
```

It reads and writes the `scrollTop` of the element's nearest ancestor that scrolls vertically (whose `overflow-y` is `auto` or `scroll`), or of the document when it has none. Its key works the same way as `memoryScroll`'s. Because it restores the position when the content renders, it suits a pane that a layout keeps while its routes come and go, and content that only renders once its data has loaded: restoring when the pane itself rendered would find nothing yet to scroll back to.

## scrollTo

This modifier always scrolls the document to the given position when it renders and when the key changes.

Example:

```glimmer-ts
import scrollTo from "memory-scroll/modifiers/scroll-to";

<template>
  <div {{scrollTo position=0 key=model.id}} />
</template>
```

# Components

## MemoryScroll

Example:

```glimmer-ts
import MemoryScroll from "memory-scroll/components/memory-scroll";

<template>
  <MemoryScroll @key="my-fancy-pane">
    {{#each items as |item|}}
      <a href={{item.url}}>{{item.name}}</a>
    {{/each}}
  </MemoryScroll>
</template>
```

`MemoryScroll` does just two things: when its about to be
destroyed it saves its element's scroll position into a Service (which
is Ember's standard way to maintain long-lived application state). And
when it's just been rendered, it looks in the service to see if it
should set its scroll position.

All the rest is up to you, so it's easy to use as a drop-in
replacement for any `<div>` that is already styled for scrolling.

The `key` attribute is mandatory and it determines what constitutes
"the same" component that should share memory. The simplest usage is
to use a constant string ID. A more advanced usage is to use part of
your model data so the memory is context-dependent, like:

```glimmer-ts
<template><MemoryScroll @key="person-detail/{{model.id}}" /></template>
```

## RememberDocumentScroll

If instead you want to remember the scroll position of the document itself, you can use:

```glimmer-ts
import RememberDocumentScroll from "memory-scroll/components/remember-document-scroll";

<template><RememberDocumentScroll @key={{model.id}} /></template>
```

Its key works the same way as `MemoryScroll`, but it reads and writes `document.documentElement.scrollTop()`.

## RememberPaneScroll

The component form of `rememberPaneScroll`: it remembers the scroll position of the nearest scrolling ancestor of the `<div>` it renders, restoring it when it renders.

```glimmer-ts
import RememberPaneScroll from "memory-scroll/components/remember-pane-scroll";

<template>
  <RememberPaneScroll @key="results/{{this.page}}">
    {{#each this.results as |item|}}
      <a href={{item.url}}>{{item.name}}</a>
    {{/each}}
  </RememberPaneScroll>
</template>
```

## ScrollTo

This component always scrolls the document to the given position when it renders and when the key changes.

Example:

```glimmer-ts
import ScrollTo from "memory-scroll/components/scroll-to";

<template>
  <ScrollTo @position={{0}} @key={{model.id}} />
</template>
```

