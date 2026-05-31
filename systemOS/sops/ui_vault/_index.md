# UI Vault — Component Index

All components use Forest Cream CSS variables from `_tokens.css`.
They are standalone `.tsx` files — no cross-imports between vault files.
The coder model should read the relevant files below and stitch them into the requested page.

## Components

| File | What it is | When to use |
|------|-----------|-------------|
| page_shell.tsx | App shell: fixed sidebar + top header + scrollable main area | Any dashboard, admin panel, internal tool |
| stat_card.tsx | Metric card: label + large value + unit + optional trend badge | Overview/stats pages |
| data_table.tsx | Table with header, rows, badge cells, action column | Product lists, order history, inventory |
| card.tsx | Generic content card with optional title, subtitle, footer | Any grouped content |
| form_row.tsx | Form field: label + input or select or textarea, with error state | Settings, create/edit forms |
| badge.tsx | Inline status chip (pending/running/success/error/custom) | Tables, cards, tags |
| hero_section.tsx | Marketing hero: headline + subtitle + two CTA buttons + optional image | Landing pages, product pages |
| nav_bar.tsx | Horizontal nav: logo left, links centre, CTA right | Marketing sites, public pages |
| empty_state.tsx | Empty/zero state: icon + message + optional action button | Empty tables, no-results views |
| modal.tsx | Overlay dialog: backdrop + panel + header + body + footer actions | Confirmations, detail drawers, forms |

## Usage pattern

1. Copy `_tokens.css` into the project `src/index.css` (or import it).
2. Copy whichever vault components the page needs into `src/components/`.
3. Compose them in `src/App.tsx` or page files.
4. All colours come from CSS variables — change the theme by swapping `data-theme="dark"` on `<html>`.
