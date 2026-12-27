# Theme test vectors

Rows by which an end in any language tests its reading of the theme. The rules they follow are in cl-stack, [theme.md](https://github.com/egao1980/cl-stack/blob/main/docs/capabilities/theme.md). Path in Lisp: `(theme-protocol:theme-vectors-pathname "widgets.json")`.

Every file is one object with `format` and `version`. A row that changes its answer changes `version`. New rows do not. Names are lower case.

## `component-style.json`

Which token applies ("The rules as text").

| Member | Meaning |
|--------|---------|
| `rules` | the document of a small theme, made so that a wrong reading of any one rule gives a wrong row |
| `rows[].theme` | `rules`, or `default`: the theme of `default-theme.json` |
| `rows[].component`, `variant`, `states` | what is asked. `normal` is always active and not listed. The order of `states` means nothing |
| `rows[].style` | the answer: property to token name. A property that is not there has no token |

## `default-theme.json`

The default theme, `(theme-json *default-theme*)`: format `canvas-theme`, version 1.

## `widgets.json`

The table from widget to theme component, for an end to read or to generate code from.

| Member | Meaning |
|--------|---------|
| `widgets[].kind` | a node class of ui-protocol |
| `parts[].part` | `self` is the widget itself and always first |
| `parts[].component` | a component of the theme; `null`: the theme says nothing of this part |
| `parts[].variant` | the variant, `base` for none |
| `parts[].variant-by` | in place of `variant`: `prop` names a prop, `values` holds pairs of its value and the variant; `base` when none fits |

## `widget-theme.json`

A widget in a state to component, variant and theme states ("Who computes which state").

| Member | Meaning |
|--------|---------|
| `note` | for the reader |
| `kind`, `props` | the node |
| `given` | the states the caller knows: `true` for the whole node, or `[part, index]` |
| `part` | a part, or `[part, index]` for one of a row; indices count from 0 |
| `component`, `variant`, `states` | the answer. `states` are the theme's, weakest first; their order means nothing |

## `fonts.json`

Which font of a list is used ("Fonts").

| Member | Meaning |
|--------|---------|
| `generic` | the names that every platform has a font for |
| `families` | the token's list |
| `installed` | the families the system has |
| `platform` | `apple`, `windows` or `linux` |
| `use` | the family to use; a generic name stands for the platform's font of that kind; `null`: none is there, use the platform's UI font |
