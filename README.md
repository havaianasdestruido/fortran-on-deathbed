# Fortran-On-Deathbed ⚰️

A Rails-style web framework in modern Fortran that exports a **100% static site** you can host on **GitHub Pages**.

> This started as a joke. It's now a framework. Both facts remain true.

Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair).

## Status

🚧 **Foundation phase (Phase 00).** The repository currently includes the Fortran package/test harness and a hand-written static Pages hello page. Framework features are planned; see [PLAN.md](PLAN.md) for the roadmap.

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

## Requirements

- `gfortran` ≥ 13 (Fortran 2018)
- [`fpm`](https://fpm.fortran-lang.org/)

## Build and test

Run from the repository root:

```sh
fpm build
fpm test
```

The GitHub Actions CI workflow runs both commands on Linux with gfortran 13.

## GitHub Pages

The hand-written `dist/index.html` is deployed by `.github/workflows/pages.yml` when pushed to `main` (or manually via `workflow_dispatch`). Enable GitHub Pages for the repository with **GitHub Actions** as the build and deployment source. The workflow uploads `dist/` as a Pages artifact and deploys it; no application server or runtime is involved.

## License

MIT. See [LICENSE](LICENSE).
