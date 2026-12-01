;; extends

; JSX element: aj = whole element (ij lives in utils/editor.lua)
(jsx_element) @jsx_element.outer
(jsx_self_closing_element) @jsx_element.outer

; JSX attribute: ax = whole attribute, ix = its value
(jsx_attribute) @jsx_attribute.outer
(jsx_attribute (_) @jsx_attribute.inner .)
