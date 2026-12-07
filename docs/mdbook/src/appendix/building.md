# Building this book

## Local

```sh
mdbook build docs/mdbook      # output in docs/mdbook/book
mdbook serve docs/mdbook      # live reload
make docs
make docs-serve
```

Requires [mdBook](https://github.com/rust-lang/mdBook) on your PATH.

## GitHub Pages

The workflow `.github/workflows/mdbook.yml` builds the book on pushes that touch `docs/mdbook/**` and deploys via GitHub Pages (Actions). In the repository settings, set Pages → Source to GitHub Actions.

The book’s `site-url` in `book.toml` is `/tprompt/` for project pages under `https://<user>.github.io/tprompt/`. Adjust if your Pages URL differs.
