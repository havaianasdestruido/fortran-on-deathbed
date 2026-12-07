# Fortran-On-Deathbed ⚰️

A Rails-style web framework in modern Fortran that exports a **100% static site** you can host on **GitHub Pages**.

> This started as a joke. It's now a framework. Both facts remain true.

Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair).

## Status

🚧 **Foundation (Phase 00).** The repository skeleton, minimal test harness, CI, and a hand-written static Pages hello page are in place. See [PLAN.md](PLAN.md) for the roadmap.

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

## Phase 00: build, test, and deploy

Requirements: `gfortran` ≥ 13 (Fortran 2018) and [`fpm`](https://fpm.fortran-lang.org/).

```sh
fpm build
fpm test
```

GitHub Actions runs both commands on Linux for pushes and pull requests. The Pages workflow uploads the hand-written `dist/` directory and deploys it to GitHub Pages on pushes to `main` (or via **Actions → Deploy static hello page → Run workflow**). Enable GitHub Pages with **GitHub Actions** as the build and deployment source in repository settings. The workflow publishes `dist/index.html`; it does not yet invoke a framework exporter.

## License

MIT; see [LICENSE](LICENSE).
