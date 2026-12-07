# Fortran-On-Deathbed ⚰️

A Rails-style web framework in modern Fortran that exports a **100% static site** you can host on **GitHub Pages**.

> This started as a joke. It's now a framework. Both facts remain true.

Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair).

## Status

🚧 **Foundation (Phase 00).** The repository currently contains the project skeleton, a minimal test, CI, and a hand-written static Pages hello page. Framework features are planned; see [PLAN.md](PLAN.md) for the roadmap.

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

- `gfortran` 13 or newer (Fortran 2018)
- [`fpm`](https://fpm.fortran-lang.org/)

## Build and test

From the repository root, run:

```sh
fpm build
fpm test
```

GitHub Actions runs both commands on Linux for pushes and pull requests. The current test is a deliberately tiny foundation sanity check; the test harness will grow with the framework.

## GitHub Pages

The Pages workflow publishes the hand-written `dist/index.html` on pushes to `main` (or when manually dispatched). It uploads `dist/` with `actions/upload-pages-artifact` and deploys it with `actions/deploy-pages`. In the repository's GitHub settings, enable **Pages → Build and deployment → GitHub Actions**. Once enabled and the workflow has run successfully, the hello page is available at the repository's Pages URL.

## License

MIT. See [LICENSE](LICENSE).
