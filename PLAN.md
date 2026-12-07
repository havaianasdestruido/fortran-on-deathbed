# PLAN.md — Fortran-On-Deathbed

> *A Rails-style web framework in modern Fortran. Joke name, real framework.*
> Inspired by [cobol-on-wheelchair](https://github.com/azac/cobol-on-wheelchair) (CoW), which itself started as a joke (COBOL-ON-COGS).

## 🎯 GOAL

**The exported `.html` must be 100% hostable on GitHub Pages as a static site.**

`deathbed export` produces a `dist/` folder (or a single self-contained `index.html`) that you can push to GitHub Pages **with no server, no CGI, no runtime, no external services**. If it needs anything beyond static file hosting, it is a bug.

Everything else in this plan (router, controllers, ORM, generators) exists to serve that goal.

## TLDR

- CoW is a **single-binary CGI**: Apache rewrites everything to `the.cow`, which reads `PATH_INFO`, scans a route table, dynamically `CALL`s a controller, and renders `{{var}}` HTML templates.
- Deathbed keeps CoW's conventions (routes → controllers → views) but replaces the runtime: **Fortran runs at build time and pre-renders every route to static HTML** (Mode A, guaranteed).
- Dynamic behavior (forms, sessions, writes) comes from an optional **client-side runtime**: Fortran → WebAssembly + SQLite-WASM, still 100% static hosting (Mode B, experimental).
- Biggest technical gap vs. COBOL: **Fortran has no `CALL` by name**. Solution: code generation (`deathbed generate`) emits the dispatch table.
- "Close to Rails" = covering Rails' **conventions and workflow** (checklist in §6), not its server-side runtime features or its metaprogramming.

---

## 1. Analysis of cobol-on-wheelchair

> Note: GitHub blocks automated reading, so this analysis is based on the README, `tutorial/index.md`, an excerpt of `cow.cbl`, and DeepWiki's documentation. I did not see the full source. Items marked ⚠ should be verified by cloning the repo before Phase 01.

### Architecture

```
cobol-on-wheelchair/
├── cow.cbl           # dispatcher + getquery / checkquery subprograms
├── config.cbl        # route table (COPYed at compile time)
├── cowtemplate.cbl   # template engine
├── downhill.sh       # build: compiles everything into the.cow
├── .htaccess         # front controller (mod_rewrite → the.cow/$1)
├── controllers/*.cbl # one subprogram per route
└── views/*.cow       # HTML with {{variable}}
```

### Request flow

1. Apache + `mod_rewrite`: anything that is not a file/dir goes to `the.cow/<path>`.
2. `the.cow` (CGI) prints the header and calls `getquery` (reads `PATH_INFO`).
3. Loop over `routing-pattern(1..nroutes)` calling `checkquery` (tokenizes segments, extracts `%placeholders` into `query-values`).
4. First match: `CALL routing-destiny(n)` — the controller runs, fills variables, calls the template.
5. No match: prints `Cobol-on-Wheelchair error: query pattern not found`.

### What CoW has / doesn't have

| Has | Doesn't have |
|---|---|
| Pattern routing with path variables | Models / database |
| Controllers as subprograms | POST/GET query string (README: "on the way") |
| `{{var}}` templates | Sessions, cookies, CSRF, flash |
| Single build script | Layouts, partials, template loops |
| Docker + Apache config | Tests, CLI, generators, migrations |

### Lessons for Deathbed

- ✅ **Strong conventions and a simple folder layout** (`controllers/`, `views/`) — that's what gives the Rails feel.
- ✅ **Single artifact** deployment is easy → Deathbed's equivalent is a single `dist/`.
- ⚠ The route table is **fixed-size** (`occurs 10 times` in the excerpt I saw; the tutorial says up to 99) with `pic x(999)` per field. Deathbed: allocatable tables.
- ⚠ `nroutes` is set by hand. Deathbed: generated from the routes file.
- ❌ CGI = one process per request and requires Apache. Deathbed: no request-time server at all.
- ❌ No visible HTML escaping in templates. Deathbed: **escape by default**.

---

## 2. Design decisions

| Topic | Decision | Reason |
|---|---|---|
| Language | Fortran 2018, `gfortran` ≥ 13 | OOP (derived types, `extends`, `deferred`), `iso_c_binding`, `submodule` |
| Build | `fpm` (Fortran Package Manager) + thin `Makefile` | `fpm` handles dependencies; Makefile covers generators |
| **Primary output (Mode A "Embalmed")** | **Static site generator**: Fortran binary renders every GET route to `dist/**/index.html` at build time | The only mode that is guaranteed to work on GitHub Pages |
| **Optional output (Mode B "Undead")** | Fortran → **WebAssembly** runtime + SQLite-WASM, driven by a tiny JS shim, all in `dist/` | Brings forms/writes/sessions back without a server. Toolchain: LFortran has a WASM backend (beta; verify feature coverage in Phase 10) |
| Single-file export | `deathbed export --single` → one `index.html` with inlined CSS/JS/WASM (base64) and hash routing | Literal "the exported .html" |
| Dev server | Single-process HTTP server (C-interop sockets), same render pipeline as export | Preview only; never used in production |
| Controller dispatch | **Generator emits `select case`** (build) · `dlopen/dlsym` (dev hot reload) | Fortran has no reflection and no `CALL` by string |
| Strings | Custom `str_t` (`allocatable character(:)`) + `string_map` | Avoid `character(len=999)` everywhere |
| Templates | `.drip` with `<%= expr %>`, `<% for %>`, `<%# %>`; **compiled to Fortran** at build time | No `eval` in Fortran, so templates become code |
| Database | SQLite at **build time** (data → pages); same file/JSON snapshot shipped to the client in Mode B | Zero setup |
| Convention | Convention over configuration, like Rails | That's the point of the project |

> **Golden rule:** where Rails uses metaprogramming, Deathbed uses **code generation**. Where Rails uses a server, Deathbed uses **build-time rendering** or **client-side WASM**.

### Naming (joke, but consistent)

| Rails / CoW | Deathbed |
|---|---|
| `rails` CLI | `deathbed` |
| `the.cow` | `the.coffin` (build-time binary) |
| `downhill.sh` | `last_rites.sh` (wrapper around `fpm build`) |
| `.cow` template | `.drip` |
| `rails server` | `deathbed wake` (dev preview) |
| *(Jekyll/Hugo build)* | `deathbed embalm` (alias: `export`) → `dist/` |
| `rails console` | `deathbed seance` (SQL REPL; Fortran has no REPL) |
| `db:migrate` | `deathbed db:resurrect` · rollback = `db:bury` |

---

## 3. GitHub Pages constraints (and what they force)

| Constraint | Consequence in Deathbed |
|---|---|
| Static files only; no server code, no CGI, no custom headers | No request-time Fortran. Security headers go in `<meta>` tags where possible |
| Project sites live under `/<repo>/` | **Base-path aware** everything: `link_to`, route helpers, assets, redirects (`config.base_path`) |
| No URL rewriting; unknown paths → `404.html` | Every route is exported as `path/index.html`; `404.html` is generated; Mode B uses it as SPA fallback |
| No HTTP 3xx from the app | `redirect_to` becomes a page with `<meta http-equiv="refresh">` + JS redirect |
| Only GET | Writes only exist client-side (Mode B) or are disabled in Mode A |
| Jekyll runs by default | Always emit `.nojekyll` |
| Case-sensitive paths, soft size limits (check current GitHub docs) | Lowercase slugs, link checker, size report on export |
| Custom domain via `CNAME` | `config.cname` → emits `CNAME` |

### Rails features that cannot exist server-side, and their replacements

| Rails feature | In Deathbed on GitHub Pages |
|---|---|
| Server sessions / cookies | `localStorage` (Mode B); none in Mode A |
| CSRF | Not applicable (no server to protect); documented |
| POST/PUT/DELETE handlers | Client-side handlers in Mode B writing to SQLite-WASM (IndexedDB/OPFS) |
| Dynamic `/posts/:id` | **`static_paths`**: controller enumerates ids at build time → one page each |
| Server-rendered pagination/search | Pre-render pages `/posts/page/2/…`; search via a build-time JSON index |
| Action Cable / Jobs / Mailer | Out of scope |

---

## 4. Target project structure

```
my_app/
├── app/
│   ├── controllers/      posts_controller.f90
│   ├── models/           post.f90
│   ├── views/
│   │   ├── layouts/      application.drip
│   │   └── posts/        index.drip  show.drip  _form.drip
│   └── helpers/
├── config/
│   ├── routes.f90        # route DSL
│   ├── database.toml
│   └── app.toml          # base_path, cname, export mode
├── db/
│   ├── migrate/          20261207_create_posts.f90
│   └── development.sqlite3
├── public/               # copied as-is to dist/
├── test/
├── dist/                 # ← exported site (git-ignored; deployed to Pages)
├── .github/workflows/pages.yml
├── fpm.toml
└── last_rites.sh
```

### What user code should look like

```fortran
! config/routes.f90
subroutine draw_routes(r)
  type(router_t), intent(inout) :: r
  call r%root("home#index")
  call r%resources("posts", only=["index", "show"])   ! static: read-only pages
  call r%get("/about", "pages#about", name="about")
end subroutine
```

```fortran
! app/controllers/posts_controller.f90
module posts_controller
  use deathbed
  use post_model
  implicit none
contains
  subroutine index(c)
    class(controller_t), intent(inout) :: c
    call c%assign("posts", post_all())
    call c%render()                       ! → app/views/posts/index.drip
  end subroutine

  subroutine show(c)
    class(controller_t), intent(inout) :: c
    call c%assign("post", post_find(c%params%get_int("id")))
    call c%render()
  end subroutine

  ! Build-time enumeration of /posts/:id  (replaces the server)
  subroutine static_paths(ids)
    integer, allocatable, intent(out) :: ids(:)
    ids = post_ids()
  end subroutine
end module
```

```erb
<!-- app/views/posts/index.drip -->
<h1>Posts</h1>
<% for post in posts %>
  <article><a href="<%= post_path(post.id) %>"><%= post.title %></a></article>
<% end for %>
```

`post_path(id)` returns `/<base_path>/posts/<id>/` — correct under a GitHub Pages project subpath.

### CI deploy (target `pages.yml`)

```yaml
name: pages
on: { push: { branches: [main] } }
permissions: { contents: read, pages: write, id-token: write }
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: sudo apt-get update && sudo apt-get install -y gfortran libsqlite3-dev
      - run: ./last_rites.sh && ./the.coffin embalm --out dist
      - uses: actions/upload-pages-artifact@v3
        with: { path: dist }
  deploy:
    needs: build
    runs-on: ubuntu-latest
    environment: { name: github-pages }
    steps:
      - uses: actions/deploy-pages@v4
```

---

## 5. Phases

Every phase ends with something runnable **and** something deployable to GitHub Pages.

### Phase 00 — Foundation
- Repo, MIT license, `fpm.toml`, CI (build + tests on Linux).
- `pages.yml` skeleton that deploys a hand-written `dist/index.html`.
- Test library (`test-drive` or a minimal custom one).
- **Done when:** `fpm test` is green and a hello page is live on GitHub Pages.

### Phase 01 — "Wheelchair": static clone of CoW
Goal: prove the idea before investing.
- Route table with `%placeholders`, controllers as subroutines, generated `select case` dispatch.
- `{{var}}` templates and `last_rites.sh`.
- Instead of CGI: iterate over all routes and **write `dist/<route>/index.html`**.
- **Done when:** `deathbed embalm` outputs `dist/hello/world/index.html` and it is live on Pages.

### Phase 02 — Core utilities
- `str_t`, split/join/trim, URL encode/decode, HTML escape, slugify.
- `string_map` (hash map), dynamic list, string builder.
- **JSON** and **TOML** parser/writer (config, search index, data snapshots).
- Safe file/dir utilities (mkdir -p, copy tree, path normalization).
- **Done when:** unit tests cover edge cases (unicode, huge strings, `..` in paths).

### Phase 03 — Dev preview server
- Minimal HTTP server via `bind(C)` sockets (single process, `poll`, GET only).
- Serves `dist/` or renders on demand with the **same pipeline as export** (so preview == production).
- File watcher + incremental rebuild; `dlopen/dlsym` controller reload.
- **Done when:** `deathbed wake` previews the site at `localhost:3000`, including under a simulated `/<repo>/` base path.

### Phase 04 — Rails-style router
- `get`, `root`, `resources` (+ `only`/`except`), `namespace`, named routes.
- Dynamic segments + **`static_paths`** enumeration at build time.
- **Base-path-aware route helpers** (`post_path(id)`, `posts_path()`), generated.
- Allocatable route tables generated from `config/routes.f90`; `deathbed routes` prints them.
- Generated `404.html`; warning for dynamic routes with no `static_paths`.
- **Done when:** a nested `resources` app exports every page and `deathbed routes` matches `rails routes` output style.

### Phase 05 — Controllers & response (static semantics)
- `controller_t`: `params` (route + build-time), `render`, `render_json` (writes `.json` files), `head`.
- `before_action` / `after_action`.
- `redirect_to` → meta-refresh + JS redirect page.
- Flash/session API compiled to **no-ops with warnings in Mode A**, real `localStorage` implementation in Mode B.
- **Done when:** a controller with filters renders layouts and a redirect page that works on Pages.

### Phase 06 — Views & `.drip` templates
- `.drip → .f90` compiler: `<%= %>`, `<% if/for %>`, comments, `yield` layouts, partials.
- **HTML escape by default**, explicit `raw()`.
- Helpers: `link_to`, `image_tag`, `stylesheet_link_tag`, `form_with` (static → Mode B hook), `meta_tags`, `canonical_url`.
- **Done when:** layout + partial + loop render a list coming from the controller, with correct relative/base-path URLs.

### Phase 07 — Models & ORM ("ActiveRecord for the afterlife")
- SQLite layer (`sqlite3_prepare/bind/step`), always parameterized.
- Generator creates, from the schema: derived type, `find`, `all`, `where`, `order`, `limit`, `create`, `update`, `destroy`, `post_ids()`.
- Chainable query builder, validations (`presence`, `length`, `uniqueness`, `format`), callbacks.
- `belongs_to` / `has_many` via `*_id` convention.
- Export of a **data snapshot** (`dist/data/*.json` and/or `db.sqlite`) for Mode B.
- **Done when:** `Post`/`Comment` CRUD works in tests, and a build renders pages from DB rows.

### Phase 08 — Migrations, CLI, generators
- `deathbed new app`, `generate model|controller|scaffold|migration`, `db:resurrect`, `db:bury`, `db:seed`, `routes`, `wake`, `embalm`, `test`.
- Migrations in Fortran (`create_table`, `add_column`, `add_index`) + `schema_migrations`.
- `generate scaffold` creates model + migration + controller + views + routes + tests; **read-only static pages by default**, `--interactive` adds Mode B write support.
- `deathbed new` also generates `.github/workflows/pages.yml`.
- **Done when:** `deathbed new blog && deathbed generate scaffold post title:string body:text` → site deployed on Pages in under 5 minutes.

### Phase 09 — Static-export hardening
- `.nojekyll`, `CNAME`, `sitemap.xml`, `robots.txt`, `404.html`, RSS/Atom feed.
- Asset pipeline: concat + content digest in filename + manifest; copies `public/`.
- `config.base_path` applied everywhere; **link checker** and **orphan-file report** on export.
- Security within static limits: escape-by-default tests, `<meta>` CSP, `rel=noopener`, no inline secrets in `dist/`.
- Export report: file count, total size, largest files (warn near Pages limits).
- **Done when:** the export passes the acceptance suite in §7 on a clean checkout.

### Phase 10 — Interactivity without a server (Mode B + Turbo)
- **Turbo Drive/Frames** (vendored JS) over the static pages: fast navigation, partial updates.
- **Client runtime**: Fortran controllers compiled to WASM (LFortran WASM backend or Emscripten route — verify coverage; fall back to a minimal JS shim that calls only the Fortran functions that compile), SQLite-WASM persisted in OPFS/IndexedDB, `localStorage` sessions/flash.
- Client-side form handling (`form_with` submits to the WASM handler, never to a server) and `turbo_stream`-style DOM updates.
- Client-side routing via History API + `404.html` fallback; **hash-routing** for `--single`.
- `deathbed export --single` → one self-contained `index.html`.
- **Done when:** the demo's comment form adds a comment (persisted across reloads) on a page served by `python -m http.server` and on GitHub Pages — no backend.

### Phase 11 — Quality, docs, demo
- Demo: **complete blog** (posts, comments, tags, pagination, search) deployed live on GitHub Pages.
- "Getting Started" guide in `docs/`, including the "static-hosting rules" from §3.
- Honest benchmarks: build time per page, `dist/` size, WASM load time.
- Release v0.1: Linux x86_64 binary + Docker image.
- **Done when:** someone outside the project follows the guide from zero and has a live Pages site without help.

---

## 6. "Close to Rails?" checklist

(✔ = must be complete · ◐ = partial is acceptable · ✖ = out of scope)

| Rails feature | Deathbed | Phase |
|---|---|---|
| MVC folder conventions | ✔ | 01/08 |
| REST routing (`resources`, named, namespace) | ✔ | 04 |
| Controllers + filters | ✔ | 05 |
| Strong params | ◐ (Mode B only; no server params in Mode A) | 05/10 |
| Session, cookies, flash | ◐ (`localStorage`, Mode B) | 05/10 |
| ERB-like views, layouts, partials, helpers | ✔ | 06 |
| ORM + validations + associations | ◐ (SQLite; `has_many`/`belongs_to`) | 07 |
| Migrations | ✔ | 08 |
| Generators / scaffold | ✔ | 08 |
| Asset digest + static files | ✔ | 09 |
| Sitemap / 404 / base-path / link checker | ✔ (static-only bonus) | 09 |
| Hotwire / Turbo | ◐ (Drive + Frames; Streams client-side) | 10 |
| Integration tests (`test/`) | ✔ | 00/11 |
| Hot reload in dev | ◐ (`dlopen`) | 03 |
| Console | ◐ (`seance` = SQL REPL) | 08 |
| **100% static hosting on GitHub Pages** | ✔ (**the goal**) | all |
| CSRF / server sessions / headers | ✖ (no server; documented) | — |
| Active Job, Action Mailer, Action Cable | ✖ | — |
| Postgres / multiple DBs | ✖ | — |

---

## 7. Acceptance suite for the GOAL (runs in CI on every push)

1. **No-server test:** `python -m http.server -d dist` serves the whole app; every route returns 200 and the content is correct.
2. **Subpath test:** run the same suite with `base_path=/deathbed-demo/` — no broken links, assets or redirects.
3. **Link checker:** zero internal broken links; zero references to `localhost`, absolute `/` paths that ignore `base_path`, or non-allowlisted hosts.
4. **Zero runtime dependencies:** `dist/` has no CGI/Fortran binary, no `.f90`, no `.sqlite` unless Mode B asks for it.
5. **Pages dry run:** `.nojekyll` present, `404.html` present, case-sensitive paths verified, size report under the configured limit.
6. **Deploy test:** `pages.yml` deploys the demo to GitHub Pages and a post-deploy smoke test fetches `/`, a dynamic page, and `404`.
7. **Single-file test:** `export --single` output opens from `file://` and navigates all routes via hash routing.

---

## 8. Risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Fortran → WASM toolchain is immature (LFortran is beta; subset of the language) | **High** for Mode B | Mode A is the guaranteed path; Mode B is gated by Phase 10 spikes; keep the JS shim minimal and fall back to read-only pages |
| Fortran has no reflection / `CALL` by name | High | Code generation + `dlopen` in dev |
| Dynamic Rails features have no static equivalent | Medium | Explicit replacement table (§3); warnings at build time instead of silent failure |
| Base-path bugs only show up on Pages | Medium | Subpath test in CI (§7.2) |
| Fixed-length strings and formatted I/O | Medium | Allocatable `str_t` from Phase 02 |
| Templates compiled to Fortran slow the dev loop | Medium | File watcher + incremental `fpm`; `dlopen` reload |
| Site size / file count limits on Pages | Low | Export size report; digest + gzip-friendly assets |
| "Entire Rails" scope creep | High | Follow §6; anything else is post-1.0 |
| Over-promising performance | Low | Say "fast enough"; publish real build-time benchmarks |

---

## 9. Definition of done (v1.0)

1. `deathbed new` + `generate scaffold` + `db:resurrect` + `embalm` produce a working site with no manual edits.
2. **The §7 acceptance suite passes in CI and the demo is live on GitHub Pages.**
3. All ✔ items in §6 are implemented and tested.
4. CI green with `-fcheck=all` and sanitizers.
5. Demo blog + one-page guide per concept.
6. README with the mandatory disclaimer: *"This started as a joke. It's now a framework. Both facts remain true."*

---

## 10. Suggested execution order

`00 → 01` (live on Pages in days) → `02 → 03 → 04 → 05 → 06` ("Rails without a database", already deployable) → `07 → 08` (becomes real Rails-like) → `09` (hardening for Pages) → `10` (interactivity, riskiest) → `11`.
