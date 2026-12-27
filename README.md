# theme-protocol

The look of a user interface as data: typed tokens in a light and a dark scheme, the facts that give them to components, the rules that pick one, and the table from a widget to its component. For every end that draws: a page, a window, a terminal, a view in another language.

Nickname `stack-theme`. Contract: [theme.md](https://github.com/egao1980/cl-stack/blob/main/docs/capabilities/theme.md). MIT.

The code is from [canvas-protocol](https://github.com/egao1980/canvas-protocol) (0.11.0 to 0.21.0), with its history. canvas-protocol 0.22.0 depends on this system and exports the same symbols, so `canvas:make-theme` is `theme-protocol:make-theme`, and programs change nothing.

## Use

```lisp
(asdf:load-system "theme-protocol")

(stack-theme:theme-value stack-theme:*default-theme* :radius)                ; => 8, logical pixels
(stack-theme:theme-color-hex
 (stack-theme:theme-value stack-theme:*default-theme* :bg :scheme :dark))    ; => "#111114"

;; which tokens a component takes in a state
(stack-theme:component-style stack-theme:*default-theme* :table-row :states '(:hover))
;; => (:BACKGROUND :SURFACE)

;; a theme of your own
(defvar *mine*
  (stack-theme:derive-theme stack-theme:*default-theme* :name :mine
    :tokens (list (stack-theme:make-theme-token :accent :color
                    (stack-theme:parse-theme-color "#b3261e")
                    (stack-theme:parse-theme-color "#f2b8b5")))))

;; from a widget to the theme: component, variant, states
(stack-theme:widget-theme :text-input '(:error "Bad") '(:focused t) :control)
;; => :FIELD, :BASE, (:FOCUSED :INVALID)
```

- **A name the theme lacks** signals `canvas-unknown-token`, with the restart `use-value`. The conditions keep the names they had in canvas-protocol; their root is `canvas-error`.
- **Why a token applies:** the rules are a Datalog program, `(theme-style-program theme)`, which `logic-protocol:explain` explains.
- **What a caller says of a widget.** `widget-theme` reads disabled, invalid, read-only and checked from the props. The caller gives the rest as a plist, each T or `(PART INDEX)`: `:hover`, `:pressed`, `:focused`, `:selected` (a row, a tab, a radio button, a sorted header); and `:disabled` when something above the node is, `:toolbar` for a child of a toolbar, `:primary` for the button that Enter presses. `(theme-widgets)` is the whole table.
- **Kept with a theme:** `(setf (theme-annotation theme key) value)` for what you work out from a theme and want to keep.
- **The properties of a component** and what they mean: canvas-protocol's README, "The facts of a component".

## An end that is not Lisp

`(theme-json theme)` is the theme as JSON, `(parse-theme-json text)` reads it. The rules as text are in theme.md. [`vectors/`](vectors/README.md) holds the widget table and rows to test an implementation against; `(theme-vectors-pathname "widgets.json")` is a file's path.

## Tests

`cl-repo test`. The files of `vectors/` are compared with what the code answers; after a change that is meant, `(theme-protocol/tests:write-vector-files)` writes them anew. What holds the facts to `canvas.css` is tested in canvas-protocol.
