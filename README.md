# Fortran-On-Deathbed ⚰️

A Rails-style web framework in modern Fortran that exports a **100% static site** you can host on **GitHub Pages**.

> This started as a joke. It's now a framework. Both facts remain true.

Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair).

## Status

🏗️ **Phase 00 — Foundation.** The repository skeleton, `fpm` manifest, `test-drive` test harness, Linux CI, and GitHub Pages placeholder (`dist/index.html`) are in place. Framework features begin in Phase 01 — see [PLAN.md](PLAN.md) for the full roadmap.

## Requirements

- `gfortran` ≥ 13 (Fortran 2018)
- [`fpm`](https://fpm.fortran-lang.org/) (Fortran Package Manager)
- Python 3 (optional, for previewing `dist/` locally)

*(SQLite will be required starting in Phase 07.)*

## Running locally

Build the library and placeholder executable:

```sh
fpm build
```

Run the test suite (uses [`test-drive`](https://github.com/fortran-lang/test-drive), fetched automatically by `fpm` on first run):

```sh
fpm test
```

Match the strict Fortran 2018 compiler flags used in CI:

```sh
fpm build --flag "-std=f2018 -Wall -Wextra -fcheck=all"
fpm test --flag "-std=f2018 -Wall -Wextra -fcheck=all"
```

Run the placeholder executable:

```sh
fpm run
```

Preview the static placeholder site locally:

```sh
python3 -m http.server 8000 -d dist
# Open http://localhost:8000/
```

## Project layout (Phase 00)

```text
.
├── app/main.f90               # Minimal executable entry point
├── src/deathbed.f90           # Minimal library module
├── test/
│   ├── main.f90               # test-drive runner
│   └── test_deathbed.f90      # Unit tests
├── dist/
│   ├── index.html             # Hand-written static hello page (Phase 00)
│   └── .nojekyll              # Disables Jekyll processing on GitHub Pages
├── .github/workflows/
│   ├── ci.yml                 # Linux fpm build + fpm test workflow
│   └── pages.yml              # GitHub Pages artifact + deploy workflow
├── fpm.toml                   # fpm package manifest
├── LICENSE                    # MIT license
└── PLAN.md                    # Multi-phase architecture and roadmap
```

## CI and GitHub Pages

- **CI (`.github/workflows/ci.yml`)** runs on pull requests and pushes to `main`. It verifies `gfortran` ≥ 13 on Ubuntu Linux and executes `fpm build` and `fpm test` with `-std=f2018 -Wall -Wextra -fcheck=all`.
- **Pages (`.github/workflows/pages.yml`)** packages `dist/` (including `.nojekyll`) with `actions/upload-pages-artifact` on pull requests, pushes to `main`, and manual runs (`workflow_dispatch`), and deploys to GitHub Pages with `actions/deploy-pages` on pushes to `main` (and manual runs).

### First-time Pages setup

1. In GitHub, open **Settings → Pages → Build and deployment**.
2. Set **Source** to **GitHub Actions**.
3. Merge to `main` (or trigger the **Pages** workflow manually via `workflow_dispatch`).
4. Once deployed, the hello page is served at `https://havaianasdestruido.github.io/fortran-on-deathbed/`.

## The idea

Write routes, controllers and views the Rails way. Fortran renders everything at build time into plain HTML. No server, no CGI, no runtime.

```fortran
! config/routes.f90
call r%root("home#index")
call r%resources("posts", only=["index", "show"])
```

```fortran
! app/controllers/posts_controller.f90
subroutine index(c)
  class(controller_t), intent(inout) :: c
  call c%assign("posts", post_all())
  call c%render()
end subroutine
```

```erb
<!-- app/views/posts/index.drip -->
<% for post in posts %>
  <h2><%= post.title %></h2>
<% end for %>
```

## Planned usage

```sh
deathbed new blog        # create an app
deathbed wake            # preview locally
deathbed embalm          # export to dist/
```

Push `dist/` to GitHub Pages (a workflow is generated for you).

## License

[MIT](LICENSE)
