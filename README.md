# Fortran-On-Deathbed ⚰️

A Rails-style web framework in modern Fortran that exports a **100% static site** you can host on **GitHub Pages**.

> This started as a joke. It's now a framework. Both facts remain true.

Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair).

## Status

🏗️ **Phase 00 — Foundation.** Package skeleton, minimal Fortran 2018 test harness, Linux CI (`fpm build` + `fpm test`), and a GitHub Pages workflow deploying a hand-written `dist/index.html` are in place. See [PLAN.md](PLAN.md) for the full roadmap.

## Requirements

- `gfortran` ≥ 13 (Fortran 2018)
- [`fpm`](https://fpm.fortran-lang.org/) (Fortran Package Manager)
- `python3` (optional, to preview `dist/` locally)
- SQLite *(planned for Phase 07; not required yet)*

## Repository layout (Phase 00)

```text
.
├── .github/workflows/
│   ├── ci.yml           # Builds and tests with gfortran >= 13 & fpm on Linux
│   └── pages.yml        # Uploads and deploys dist/ to GitHub Pages
├── dist/
│   ├── .nojekyll        # Disables Jekyll processing on GitHub Pages
│   └── index.html       # Hand-written Phase 00 placeholder page
├── src/
│   └── deathbed.f90     # Root library module
├── test/
│   ├── main.f90         # Smoke tests
│   └── test_harness.f90 # Minimal zero-dependency test harness
├── fpm.toml             # fpm manifest (Fortran 2018)
├── LICENSE              # MIT License
└── PLAN.md              # Architecture and phased roadmap
```

## Running locally

Build the library:

```sh
fpm build
```

Run the test suite:

```sh
fpm test
```

Run with the same strict Fortran 2018 compiler flags used in CI:

```sh
fpm build --compiler gfortran --flag "-std=f2018 -Wall -Wextra -Wpedantic -fcheck=all"
fpm test  --compiler gfortran --flag "-std=f2018 -Wall -Wextra -Wpedantic -fcheck=all"
```

Preview the static site locally (no server runtime required beyond static file serving):

```sh
python3 -m http.server 8000 -d dist
# Open http://localhost:8000/
```

## Deploying to GitHub Pages

1. Enable GitHub Pages once in the repository settings: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
2. Pushes to `main` (or manual triggers via **Actions → pages → Run workflow**) run `.github/workflows/pages.yml`, uploading `dist/` via `actions/upload-pages-artifact` and deploying it via `actions/deploy-pages`.
3. Pull requests run the `build` job of `pages.yml` to verify the Pages artifact without modifying the live site.

> Note: `dist/index.html` is hand-written and tracked in Git for Phase 00 only. Once Phase 01 implements `deathbed embalm`, `dist/` will be generated at build time and git-ignored.

## The idea (target API)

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
