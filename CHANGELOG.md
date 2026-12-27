# Changelog

What each trellis release changes in the projects it generates, newest first. Each section is
headed with its tag, or with `Unreleased` until it's released. Its "Action required in projects"
part lists what a project's owner must do around the update: a rule that can flag existing code,
a setting to change, or a step to do by hand. [CONTRIBUTING.md](CONTRIBUTING.md#release-trellis)
has the versioning rule.

## Unreleased

### Added

- **A web UI that starts from Pergola.** A new question, `web_library`, asked only with a web UI,
  takes `none`, the default, or `pergola`. With `pergola`, the app in `crates/<name>/web` starts
  from [Pergola](https://github.com/265866/pergola)'s React parts: its frame with the project's
  name, one page, the dark and light themes, and a place in `src/app.css` for the accent,
  secondary and page colors, which `just web-check` checks for contrast. The build works under
  `Content-Security-Policy: default-src 'self'`. Pergola's fonts ship with it, and their license
  is in the web UI's notices. `AGENTS.md` tells coding agents to build with Pergola's parts and
  variables, and Renovate moves its release tag with the web UI's other packages.

  An update answers `none`, so an existing project with a web UI gets only that line in
  `.copier-answers.yml`. A project whose app already uses Pergola can add the passage to its
  `AGENTS.md` and name Pergola in `CONTRIBUTING.md` with
  `uvx copier update --defaults --data web_library=pergola`, which leaves the app alone.

## v0.23.1

### Fixed

- **A deploy kit's check no longer reruns shellcheck once per directive.** To find whether a
  `# shellcheck disable` hides more than its line, the check reran shellcheck over the whole kit
  once for each finding a directive hid. On a kit of 11 scripts sourcing a 4,400-line library,
  with about 40 directives, that was about 40 runs: 28 CPU-minutes, longer than CI's 20-minute
  quick job allows. A directive right above its finding's own line, where shellcheck reads it, now
  needs no rerun, so such a kit costs three runs, which go at once. On that kit `just policy`
  took 46 seconds on four CPUs. Directives elsewhere are checked as before, with the same
  results, so nothing passes or fails that didn't.

## v0.23.0

### Action required in projects

- **A deploy kit's check needs shellcheck 0.11.0 exactly.** Another shellcheck can report a
  finding under another code, as 0.10.0 reports SC2317 where 0.11.0 reports SC2329, so a script
  whose directive silences one passed on one machine and failed on another. `just policy` now
  stops with an error that names both versions when the shellcheck on the `PATH` is any other.
  CI already installs 0.11.0. On a machine with a deploy kit, install the version the Set up
  section of `CONTRIBUTING.md` names. A project without a kit runs no shellcheck and needs none.

### Added

- **Slow tests that stay out of every run and still run.** `#[ignore]` fails `just dylint`, so a
  test too slow for every run had no sanctioned place. A test in a module named `slow` now is
  one: `default-filter` in `.config/nextest.toml` leaves it out of `just test` and CI's usual
  runs, and nextest counts it as skipped. `just test-slow` runs those tests alone, with no time
  limit. The new Slow tests workflow runs CI with them every Monday, and when started by hand,
  but only when a Rust file declares a module named `slow`. CI runs inside that workflow's run,
  so a failure fails it and GitHub reports it. A test gated on an environment variable to keep it
  out of `just test` can move into a `slow` module instead.
- **A Windows installer that requires administrator rights.** The installer can install for every
  user, under Program Files, when `release/installer-custom.iss` sets
  `#define PrivilegesRequired "admin"`, as `CloseApplications` and `SetupMutex` already could be
  set. By default it still installs for the current user alone. `docs/maintaining.md` says what an
  admin installer changes. An existing project's custom file keeps its old comment, which names
  only the two older defines.

### Fixed

- **The release checks a deploy kit with the shellcheck CI uses.** The release job ran
  `just policy-release` with the runner's own, older shellcheck, while CI installed 0.11.0. A
  script that silences SC2329 with a reason passed CI and then failed the release, before anything
  was tagged. Both of the release job's install steps now install shellcheck 0.11.0 too.
- **The docs name the CI job that runs a service's image.** `CONTRIBUTING.md` and
  `docs/maintaining.md` said the `Container image` job runs the image with `--version`. That job
  only builds it; the `Run the image` jobs run it. A new service's `tests/command_line.rs` says so
  too. The update leaves `crates/` alone, so an existing service's test keeps the old message.
- **`docs/verifying-releases.md` runs a service's image in a way that works.** It ran the digest
  with no arguments, which starts the service, or exits with a usage error for one that needs a
  command, and a private image's page didn't say to sign in to `ghcr.io` first. It now runs the
  digest with `--version`, says to sign in first when the image is private, and points to
  `docs/install.md` for running the service.
- **Windows CI installs its tools on runners without `unzip`.** Some Windows runner images ship
  without `unzip`, which `taiki-e/install-action` 2.90.5 needed to unpack just, so a Windows job
  failed at random before any check ran. The workflows now pin 2.90.19, which falls back to `7z`.
- **The checker no longer builds with a serde_json that has advisories.** `trellis-policy` builds
  from trellis's lockfile, which moves from serde_json 1.0.154, with RUSTSEC-2026-0649, -0650 and
  -0659, to 1.0.157, and off the yanked serde 1.0.229.

## v0.22.0

### Action required in projects

- **A README needs its picture when any interface has screens, or a reason it has none.** The
  `readme` rule asked for a picture before the README's first `##` only when the first entry of
  `interfaces` was `web`, `desktop` or `terminal`. It now asks whenever `interfaces` lists one of
  them, so a service with a web UI, `interfaces = ["service", "web"]`, needs one too. `just policy`
  notes a missing picture and `just policy-release` fails on it, so the next release pull request
  fails until the README has an image before its first `##` linked to its screenshots, such as
  `[![The dashboard, with invented data](docs/screenshots/dashboard.png)](docs/usage.md#screenshots)`,
  or `[workspace.metadata.policy]` in `Cargo.toml` sets `no_readme_picture` to the reason it has
  none. A project whose first interface is one of the three already has its picture.

### Added

- **`no_readme_picture`, a way to leave the README's picture out.** A UI too small to need a
  picture, such as a web UI of one admin page, sets `no_readme_picture = "<the reason>"` in
  `[workspace.metadata.policy]`. The reason must have words in it. The update changes
  `docs/style.md` and `docs/maintaining.md`, which describe the rule. A new project whose primary
  interface has no screens but whose others do gets a README outline that asks for the picture of
  its first UI, or for the reason.

## v0.21.2

### Fixed

- **`just web-notices` accepts license ids in any case.** The SPDX specification matches license
  ids without regard to case, so a package whose `package.json` states `"license": "apache-2.0"`,
  as `@pierre/diffs` does, is now read as `Apache-2.0`. The rest stays strict: `Apache 2.0`,
  `MIT/ISC` and deprecated ids such as `GPL-2.0` are still refused, and the ids in `about.toml` and
  `web-licenses.toml` still need their exact case.
- **`just web-notices` reads packages only where an installer puts them.** A `node_modules` inside
  a package's own files, such as the `dist/node_modules` that `@pierre/diffs` ships, is part of
  that package, under its license, and no longer fails the check with "holds files but no
  package.json". Packages are read from the project's `node_modules`, the `node_modules` directly
  in each package, and Bun's `.bun` store, whose unreadable folders are now an error.

## v0.21.1

### Added

- **Debian packages in a service's image, kept current.** A new `packages` key of the `image`
  answer, a list such as `[git, openssh-client]`, gives a service's image the programs it runs.
  The image is then Debian 13 slim, set up as the distroless one is: the same libraries, user and
  group 65532, `/home/nonroot` as `HOME`, `PATH`, `SSL_CERT_FILE` and working directory. apt
  installs Debian's newest versions when the image builds, so a new `refresh-image.yml` runs the
  release workflow on `main` every Monday. When Debian has updated a package in the latest
  release's image, the workflow rebuilds it from the release's tag, signs it as a release does,
  names it in the release's notes, and moves each of the release's tags that names an image the
  release published. CI and the release build the ARM64 image under QEMU. Add packages with
  `uvx copier update --defaults --vcs-ref=:current: --data 'image={packages: [git]}'`, repeating
  the answer's other keys. A service without the key keeps its image and workflows; the update
  changes only its `docs/maintaining.md`, which documents the key.

## v0.21.0

### Action required in projects

- **Run `just check-github` after the update.** It now compares the repository's description on
  GitHub with the `description` answer, without its backticks. If it reports the description
  wrong, run `just setup-github`, which sets it.
- **To keep your repository's topics in the answers, record them.** Without a `topics` answer,
  nothing changes on GitHub, and `just check-github` notes the topics the repository has, with the
  command that records them, such as
  `uvx copier update --defaults --vcs-ref=:current: --data 'topics=[rust, self-hosted]'`. From
  then on, `just setup-github` sets exactly that list and `just check-github` reports any
  difference.

### Added

- **Descriptions and topics on GitHub, so people can find a repository.** `just setup-github` sets
  the repository's description from the `description` answer, without the backticks the crate docs
  need, since GitHub shows them as typed. A new optional `topics` answer, a list such as `[rust,
  cli]`, gives the repository's topics. trellis takes only what GitHub allows: lowercase letters,
  numbers and hyphens, starting with a letter or number, at most 50 characters each, and at most 20.
  `just setup-github` sets exactly that list, and without the answer it leaves GitHub's topics
  alone. `just check-github` reports a description or topics that differ from the answers. The
  update changes `.copier-answers.yml`, `justfile` and `docs/maintaining.md`.

## v0.20.2

### Fixed

- A binary's release archive says where its README's links work. Its `README.md` keeps the
  repository's relative links and images, which lead nowhere once unpacked, so the archive's copy
  opens with one line, a link to the repository at the release's tag, where they work, and a
  blank line, followed by the README's bytes as they are, without a leading byte order mark. It
  changes only `README.md` in the archive of a binary without a `release` answer's `files`;
  nothing else in a release changes, and the repository's `README.md` doesn't. Every such
  binary's update changes `.github/workflows/build-release.yml`, which writes the line, and
  `docs/install.md`, which says so.
- A service's `docs/stability.md` calls its links to `docs/install.md` "Container image", the
  page's title since v0.20.0, not "Install".

## v0.20.1

### Changed

- The desktop outline's Quick start examples of what an OS needs first add a media codec and a
  GPU API. The Test data rule names private, identifying or locating values, and says public data
  kept as recorded is fine when it's labelled where it lives. The style guide's Test-only code
  note says clippy's pedantic set holds for tests too.
- The generated `CONTRIBUTING.md`'s Test data rule adds that a value that isn't personal, such as
  a store's address, ZIP code or number, or a search's coordinates, can still locate its owner,
  and that a "mock" name or a "made up" comment proves nothing. Its Screenshots rule says to close
  off the program itself, not only the capture browser: a network namespace with only loopback,
  or a recorded list of the connections it opens.

### Fixed

- **A release could publish without its docs check.** This changes `.github/workflows/release.yml`
  in every project, so every project's update touches it. The release job decided whether a push
  releases from GitHub's list of the pull requests a commit belongs to, which can still be empty
  just after the merge; the check was then skipped, and release-plz, asking seconds later, could
  release anyway. The job now also reads the release pull request's number from the end of the
  squash-merged commit's subject, ` (#12)`, and counts it only if that pull request was merged as
  this very commit. A number with no pull request, such as an issue's, doesn't count; the job fails
  if GitHub can't answer otherwise. A binary or service also runs `just policy-release` after
  release-plz whenever release-plz released or a tag is left to publish and the check hadn't run, so
  nothing is built or published until it passes; `docs/maintaining.md` says how to release the tag
  after a fix. A library, whose release release-plz tags and publishes in the same step, runs the
  check on any push to `main` without a pull request's number that counts, such as one pushed
  straight to it, except the push that creates `main`. `docs/maintaining.md` says the release check
  depends on squash merges titled from the pull request, which `just setup-github` sets.

## v0.20.0

### Action required in projects

- **Rename your README's first `##` section to `## Quick start`, in the update's pull request.**
  The update changes `readme_sections` in `Cargo.toml` to `["Quick start", "Documentation",
  "License"]`, without `License` for a library without a license, but never touches `README.md`,
  so `just policy` fails until the README's `## Install`, `## Run it` or `## Use it` is renamed.
  If you set `readme_sections` to anything other than that line, `Cargo.toml` conflicts on it:
  resolve it by keeping your own extra sections, with `Quick start`, `Documentation` and `License`
  among them in that order, such as `["Quick start", "Run it on a server", "Documentation",
  "License"]`, and give the README the same sections. A project that set exactly the new line
  merges cleanly.
- **Pass `interface` and `other_interfaces` when their defaults are wrong.** Two new answers say
  what a person who uses the project sees: `interface`, the primary one, and `other_interfaces`,
  any others, each from `web` (pages in a browser), `desktop` (a window), `terminal` (a
  full-screen terminal app), `cli` (commands that print and exit) and `service` (no UI: it serves
  or produces). A library's is always `library`. trellis writes them, the primary one first, to
  `interfaces` in `[workspace.metadata.policy]`. An update takes the defaults: `interface` is
  `library` for a library, `web` with a web UI, `service` for a service and `cli` for any other
  binary, and `other_interfaces` is empty. They're wrong for a program whose window or full-screen
  terminal screens are the product, which gets `cli`, and for a web app with a command-line tool
  or desktop app beside it, which gets `web` alone. Nothing fails to tell you: with `cli` in place
  of `desktop` or `terminal`, the release check never asks for the picture and screenshots page,
  and the generated `CONTRIBUTING.md` leaves out the screenshots rules. Run the update with the
  right answers then,
  such as `uvx copier update --defaults --data interface=desktop`, or
  `uvx copier update --defaults --data interface=web --data 'other_interfaces=[cli]'`.
- **A service: check `docs/install.md`'s run command.** It runs the image with no data folder,
  published ports, devices or settings. If yours needs any, write them into the page's
  `## Run the image`, or send the reader to the README's Quick start from there; an update keeps
  your edits.
- **Turning on a web UI later names `web` among the interfaces.** An update with
  `--data web_ui=true` refuses a project whose interfaces lack `web`, rather than drop the ones it
  has: pass `--data 'other_interfaces=[web]'` with it, listing the others it has too, or, when the
  web UI becomes what a person sees first, `--data interface=web` with the old primary moved into
  `other_interfaces`. A project whose `interface` is already `web` needs only `web_ui=true`.
- If your `CONTRIBUTING.md` has a `## Documentation` section of your own, `just policy` now holds
  it to the index form: one-line entries such as `- [Title](path): what the reader does with it.`,
  and nothing else. With that section, the whole file is also held to the README's checks for HTML
  left open and for a byte order mark. The update adds a `## Documentation` section of trellis's
  own near the end of `CONTRIBUTING.md`, and every such section counts, so one of yours stays a
  second index; rewrite yours as entries, merge it into trellis's, or rename it.
- **Write the README, and a UI's screenshots, until `just policy-release` passes.** The next
  release fails until then: the release pull request's CI and the release workflow run
  `just policy-release`, which fails on a `**To write:**` prompt left in the README or a page, on a
  README without an opening paragraph and, when `interface` is `web`, `desktop` or `terminal`, on a
  README without its picture, an image linked to a page in `docs/`. `just ci` stays green
  meanwhile and prints each of those as a notice. What is wrong at any age fails `just policy` at
  once, as the `readme` rule under Added lists.

### Added

- **The `readme` structure rule**, trellis-policy's 17th, checks the README and the pages in
  `docs/`, with `interfaces`, `readme_sections` and the workspace's `license`. It checks that each
  part is there, never its wording. `just policy` fails on a missing `interfaces`, a
  `readme_sections` without `Quick start`, `Documentation` and `License` in that order (no
  `License` for a library without a license), a `## License` section that doesn't link each license
  file with a relative link, a local image that doesn't exist, a PNG under `docs/`, or one the
  README or a page shows, with a chunk other than the ones that draw the image, such as `tEXt`,
  `eXIf` or `tIME`, or with data after its `IEND` chunk, where a cropping tool can leave the
  uncropped image, a file named `.png` that isn't a PNG, an image above the README's first `##` that links a page in `docs/` without alt
  text, and a gallery, a page titled `# Screenshots` or with a `## Screenshots` section, that the
  README's index doesn't link. A Git LFS pointer named `.png` only gets a notice. The prompts, the
  opening paragraph and a UI's picture are notices there, and fail only
  `trellis-policy check --release`. `docs/style.md` lists every clause.
- **`just policy-release`** runs `trellis-policy check --release`. CI runs it on a pull request
  from a `release-plz-` branch, the release pull request or one made by hand, and the release
  workflow runs it before release-plz tags or publishes anything, when the push merged such a pull
  request or, for a binary or service, the commit already has a `v*` tag, such as one pushed by
  hand.

### Changed

- The generated `CONTRIBUTING.md`'s Code section gains a Test data rule: a fixture, stand-in, mock
  or corpus recorded or generated from real use, or an assertion copied from an older project's
  tests, is real data until every value is replaced, and a privacy guard checks shape and range,
  never a list of the values, hashed or not.
- **trellis writes `README.md` once, and an update never touches it.** A new project's README is
  an outline: the title, badges and description, then a `**To write:**` prompt for the opening,
  the features and the picture or sample, and for `## Quick start`, with `## Documentation` and
  `## License` filled in. The prompts follow the `interface` and `other_interfaces` answers: a
  screenshot of a web page or a desktop window, an SVG of a terminal screen, or a sample of a
  command's output, a service's output or a library's code, and the quick start's points for that
  kind of program. The outline
  references no image. The index lists the user's pages; `Code style` and `Maintain` move to a new
  `## Documentation` section in `CONTRIBUTING.md`. A library's dependency line stays filled in
  below the Quick start prompt. An existing project's README stays as it is, and may drop its own
  `Code style` and `Maintain` entries.
- A new project with a `web`, `desktop` or `terminal` interface also gets `docs/usage.md`, a
  screenshots page outline that an update never touches either; its `CONTRIBUTING.md` gets the
  Screenshots rules: where images live, invented data only, dark mode, a web page at a desktop and
  a phone width, a terminal screen as an SVG, PNG files without metadata, where capture code may
  live, and a privacy check before an image is committed. Its pull request template asks whether
  the privacy check ran on changed images.
- The outline's prompts carry what eight projects needed when they wrote their READMEs. For every
  interface but a library, the opening asks the owner to say when the repository is mainly one
  owner's configuration, whose Quick start is then how a change is made there, and what the program
  spends, if anything, and whether the Quick start can spend it by accident, and asks what it
  contacts and does with no key or login. Every opening asks for values such as intervals, ports and
  paths copied from the code. A desktop or terminal app's opening asks whether it reads or changes
  another program. Again for every interface but a library, the Quick start asks for every tool the
  commands call, how to remove the program, after the last step or in a section of its own, and how
  a new user gets state it won't create, with container images named in full for a web app or a
  service, and, in a private repository, the credentials cloning it needs.
- A service's Quick start adds how a reader consumes what it produces, with the credentials each
  install path has, growth per day, the long-running install, outside services' quotas and the load
  on them, restarts, and other copies. A desktop app's asks what each OS needs first, the install
  form, the OS's warning in its own words, where its files live, how an update proves genuine, and
  ends at the first window with and without a connection; its tray and shortcut points move to
  `docs/usage.md`, which already asked for them. A web app's asks whether a deploy kit suits any
  host. A command-line tool beside another interface may show its first command as a step.
- `docs/usage.md` asks a web app for demo history that looks live in the past too, jobs a capture
  waits on, identifiers that belong to no one, and stand-ins for images from other hosts. It asks a
  desktop app what it does on its own while open and never does, its frame and theme, its behaviour
  across monitors and where it reopens, and gives a window that needs a live session a "Not shown"
  line.
- The Screenshots rules say that a fixture recorded from real use is real data until every value in
  it is replaced, suggest a demo mode for a program that shows only data it gathers itself, and say
  to read a PNG by eye or with OCR, since it holds no text to search. With a `desktop` interface
  they add: turn off blur and transparency, point the program at a test data folder through its own
  setting or a demo mode rather than `APPDATA`, which crates such as `dirs` don't read, capture on
  Windows with posted messages and `PrintWindow`, which take no focus, run OCR on the capture scaled
  up 2×, and expect the capture tooling to live outside the repository.
- `CONTRIBUTING.md` and `docs/style.md` say what each file under `docs/` is to `just rule-changes`:
  the `.md` pages and their images are neither rule nor code, a `.rs` file is code, and any other
  file, such as `docs/schema.sql`, is a rule, as is an agent instruction file such as
  `docs/AGENTS.md`. The docs checks read only the pages, and fail a file with another Markdown
  extension, such as `.markdown`.
- A service's `docs/install.md` is titled "Container image".
- `docs/style.md` replaces "a short README" with what a README opens with, and in what order, and
  adds what the checks catch first in test-only code. `docs/maintaining.md` lists `README.md`, and
  `docs/usage.md` where a project has one, among the files an update never touches, says to edit
  the README by hand when an answer changes what it says, and says a release pull request holding
  only test-only changes can wait for a change that ships. `CONTRIBUTING.md`'s `just fmt-check`
  row says to run `just fmt`, not `cargo fmt`, whose stable rustfmt skips the nightly options.
  Not done, and open: excluding `tests/` from an unpublished crate's package, so release-plz
  never counts a test-only commit, needs its own check against release-plz before trellis
  could adopt it. trellis sets no `release_commits`: in this layout a lock-only dependency fix
  touches no package file, so it would stop releasing.
- A page directly under `docs/` may be indexed from a `## Documentation` section in
  `CONTRIBUTING.md`, written like the README's, instead of the README's: a page only contributors
  need, such as the code style or the maintaining guide, needn't sit in the index a stranger
  reads. `just policy` holds that section to the same entry form. Every page is still indexed
  from one of the two. A file with more than one `## Documentation` section indexes the pages each
  one links, and each is held to the form.
- `just ci` takes the branch a pull request targets, such as `just ci origin/my-rules`, and passes
  it to `rule-changes`, so `just ci` can pass on a branch stacked on another pull request. Without
  it, `rule-changes` compares with `origin/main`, as before.

### Fixed

- `just rule-changes` says "1 rule file" and "1 code file", not "1 rule files".
- With Windows among its platforms, a binary's `docs/maintaining.md` no longer gives the
  windows-2025 runners' Inno Setup `iscc` as the Windows program `release/package.sh` might call.
  With an `installer` answer the release build compiles the installer with trellis's own pinned
  Inno Setup, as the "Windows installer" part says.

## v0.19.3

### Fixed

- A project's Windows installer builds when its `release/installer-custom.iss` ends in a `[Code]`
  section. `release/installer.iss` wrote comment lines between its `#include` of the custom file and
  its own `[Setup]`, which landed in the custom file's last section, where in `[Code]` a `;` line
  isn't a comment, so ISCC stopped with "'BEGIN' expected". Only preprocessor directives come
  between them now. trellis's Windows tests build the installer with a custom file shaped like a
  real program's, `[Code]` last, and compile one that ends in each section a project commonly adds.
- trellis's `tests/installer/setup-values.sh`, which an owner moving a project's own Inno Setup
  script into `release/installer-custom.iss` can run to compare it with the one trellis writes,
  sorts its output, so a diff lines the entries up whatever order their sections come in. It says
  that sorting hides the order of `[Run]` and `[Files]` entries, and that `ISCC -e` doesn't compile
  `[Code]`, so the comparison can't stand in for a build. Its `/D` examples are quoted, since Git
  Bash drops the backslashes of an unquoted Windows path.
- With an `installer` answer, the generated `CONTRIBUTING.md`'s layout lists
  `release/installer.iss` and `release/installer-custom.iss`, and says `release/package.sh` stages
  an installer target's files.

## v0.19.2

### Added

- **A Windows installer.** The `release` answer's new `installer` key gives a Windows target a
  per-user Inno Setup installer, which the release builds and publishes as one of the target's
  files: `{x86_64-pc-windows-msvc: {app_id: <GUID>, file: "app-{version}-x64-setup.exe"}}`, with an
  optional `name`. The AppId is a GUID the owner generates once; `copier update` refuses an answer,
  passed or typed, that changes it. trellis writes `release/installer.iss`, which every update
  rewrites, and `release/installer-custom.iss` once, for the project's own `[Code]`,
  `[InstallDelete]`, icon and `[Run]` entries. The release build installs Inno Setup 7.1.1, pinned
  by its SHA-256, for each run, and `release/package.sh` stages the files to install in the new
  `STAGING` directory. The installer is unsigned. The "Windows installer" part of
  `docs/maintaining.md` has the details, and a project without the key gets no new file. Every
  Windows target shares one AppId.
- `docs/stability.md` in a public binary says what `attestation.json` holds: one Sigstore bundle
  whose statement names each release file by its name and SHA-256, which a program that updates
  itself can rely on, beside the `vX.Y.Z` tag it already named. trellis's CI now fails a change
  to either.
- Docs only, for projects that don't use the installer: the update adds the "Windows installer"
  part to a binary's `docs/maintaining.md` when Windows is one of its platforms, and the
  `attestation.json` item to a public binary's `docs/stability.md`. Nothing else changes for them.

## v0.19.1

### Fixed

- A framework's macro listed in `constructor_macros` now passes `just dylint` with that entry
  alone. `inventory::submit!`, which GPUI's `actions!` and `#[derive(Action)]` expand, writes an
  `allow(non_upper_case_globals)` around the constructor it places, and `suppression_policy`
  refused it unless `inventory` was also in `trusted_macro_crates`. A lint level such a macro
  writes around its own constructor is now left to `code_before_main`: it passes when the macro is
  listed, and otherwise only `code_before_main` reports the call, once. A level that names a lint
  group or `code_before_main`, or sits where something has turned `code_before_main` off, is
  checked as before, so the change hides nothing else.
- The generated `CONTRIBUTING.md` and the `constructor_macros` comment in `dylint.toml` say that
  GPUI places a constructor only for an action it registers: give each action
  `#[action(no_register)]`, and the project needs no entry and the lint stays strict, at the cost
  of invoking the action by name or from a keymap file. GPUI's `register_action!` always places
  one.

## v0.19.0

### Action required in projects

- **A published library with more than one crate copies its license files into each crate.**
  `just policy` now fails a published crate whose directory lacks the license files its `license`
  names: `LICENSE` under `MIT`, and `LICENSE-MIT` and `LICENSE-APACHE` under `MIT OR Apache-2.0`.
  A crate's package holds only the files under its directory, so a crate added beside the one
  trellis generated reached crates.io without its license text. The generated crate already has
  its files, and a binary, a service or an unpublished library publishes nothing, so none of them
  is affected; `just policy` on the update's branch says so in one line. Copy the files the report
  names from the root into each crate it names, before or with the update; a crate's license file
  is neither rule nor code to `just rule-changes`. Each crate's next release then carries its
  license text.

### Fixed

- `just package` checks the package of every crate under `crates/`, not only the first, and names
  the crate a file is missing from. A one-crate library passes and fails as before.
- The generated new-crate steps in `CONTRIBUTING.md` and `docs/maintaining.md` list the whole
  manifest an added crate inherits, `version`, `edition`, `rust-version`, `repository`, `readme`,
  `license` and `publish`, and the `description` crates.io requires, and, in a published library,
  say to copy the license files into the crate.
- With a `release` answer that names its own files, `docs/install.md` says to run a release file
  that is an installer, and gives `chmod +x` only when the project builds for Linux or macOS.
- A public project's release publishing job explains its 20-minute limit in its own terms.

## v0.18.0

### Action required in projects

Each item below names the command that finds it. On the update's branch, `just policy` and
`just dylint` pass in a project that none of them touch.

- **A crate takes its version from the workspace.** `just policy` now fails a member whose
  `[package] version` isn't `version.workspace = true`, as `edition`, `rust-version` and `publish`
  already must be. release-plz rewrites a crate's own version in its `Cargo.toml`, which is code,
  beside the version in the root `Cargo.toml`, which is a rule, so the release pull request failed
  "Rule changes stand alone". trellis doesn't support crates versioned apart from the workspace. In
  a code pull request, check that the crate's version matches the workspace's and write
  `version.workspace = true`.
- **A member's path dependency on another member carries no `version`.** `just policy` now fails
  one, in `[dependencies]` and `[dev-dependencies]` and their `[target]` forms, since release-plz
  rewrites that `version` when it bumps the workspace past what the requirement allows, with the
  same failure. `cargo add --path` writes the `version` of a normal dependency, so a project gets
  there without meaning to, and found out only at its second release. In a code pull request,
  remove the `version` and keep the `path`. Where both crates are published, which crates.io needs
  the version for, the report gives the two lines that move it to `[workspace.dependencies]` of the
  root `Cargo.toml` instead, with `crate.workspace = true` in the member.
- **release-plz writes no changelog into a crate.** `just policy` now fails a `release-plz.toml`
  that would update a crate's changelog in the crate's own directory, which is code, with the same
  failure, and fails a project without `release-plz.toml`, whose defaults do so. The template's
  file writes one `CHANGELOG.md` at the root and is unaffected; the report gives the fix for each
  setting that turns a crate's changelog on.
- **A project whose code places a constructor, such as through GPUI's `actions!`, lists the macro
  in `dylint.toml`.** `just dylint` runs the new custom lint `code_before_main`, which reports a
  `static` in a workspace crate that sits in a section the loader runs before `main`:
  `.preinit_array`, `.init_array` and `.ctors` on ELF targets, `__mod_init_func` or any section of
  type `mod_init_funcs` on Apple targets, and the Windows CRT's `.CRT$XI*`, `.CRT$XC*`, `.CRT$XD*`
  and `.CRT$XL*`, each with any suffix. `deny.toml` bans `ctor`, `inventory` and `linkme`, but a
  framework let in through a `wrappers` exception can still expand a constructor into the
  project's own code: GPUI's `actions!` and `#[derive(Action)]` expand `inventory::submit!`. The
  report lands on the outermost macro call in the source and names the macro to list. The lint
  takes no `expect`: list the macros in the new `constructor_macros` key of `dylint.toml`, in a
  rules pull request, each as the crate that defines it and its name, such as
  `["gpui::actions", "gpui_macros::Action"]`. A constructor one of the project's own macros writes
  stays reported, even inside a listed macro. The update adds `constructor_macros = []`; a
  `dylint.toml` that keeps its own version through a conflict needs that line under
  `[trellis_lints]`, or `just dylint` stops with "missing field `constructor_macros`".

These checks read release-plz 0.4.3, the version the template pins, whose library crate is
`release_plz_core` 0.43.0. A release pull request can change the root `Cargo.toml`, `Cargo.lock`,
changelogs and members' `Cargo.toml` files; with these checks, every way it could change code fails
at the pull request that brings it in.

### What an update changes in a project that needs no action

- **Every kind:** `Cargo.toml` and `justfile` move to the new trellis commit, and the justfile's
  `install-policy` is new, as Fixed says. `dylint.toml` gains `constructor_macros = []`, and
  `.copier-answers.yml`, `CONTRIBUTING.md`, `docs/maintaining.md` and `docs/style.md` change text.
  The first recipe that runs the checker prints `Installing trellis-policy at <commit>.` once, and
  later runs print nothing for it.
- **A binary or a service, with or without a web UI,** also changes
  `.github/workflows/release.yml`: comments in a public project; in a private one, a service's
  image job's limit drops to 45 minutes and a binary's publishing job's to 15.
- **A library, published or not,** changes nothing more.
- **A binary with a `release` answer that names its own files** also changes `docs/install.md` and
  `README.md`.

A change in any other file is the project's own, and `just policy`, `just dylint` and `just ci`
pass after the update unless an item above applies.

### Fixed

- `just install-policy`, and every recipe that runs the checker after it, could install an older
  `trellis-policy` than the pinned commit when `CARGO_TARGET_DIR`, `build.target-dir` or
  `build.build-dir` named a directory that held an older build, and record the pinned commit as
  installed, so `just policy` checked the project with the old checker, which passes a rule it
  doesn't know. cargo builds the checker at the same path at every trellis commit and doesn't look
  at the times of files in its git cache, so it took the older build as current. The checker now
  builds in a fresh directory of its own, `target/trellis-policy/build`, deleted afterwards, and
  `target/trellis-policy/trellis-rev` records the commit, size and SHA-256 of the binary it
  installed. A run installs again unless all three match, and says so in one line. A project
  already stuck on an older checker reinstalls on its next run, with nothing to delete by hand.
- A private project's release jobs keep their earlier limits, 45 minutes for the image and 15 for
  publishing; the longer ones cover the attest and sign retries, which run only in public projects.
  The image job's comment says no tag names the image until the step that tags it.
- The generated `docs/maintaining.md` gives the order that moves a root deploy kit into its crate
  and passes every check: first a code pull request that makes the kit's references to the rest of
  the repository independent of its place, such as finding the repository's root with
  `git rev-parse --show-toplevel` rather than `..` and writing a link out of the kit as a full URL,
  then the move as renames, with the links to the kit in the README and the pages under `docs/`
  fixed in the same pull request. It said to fix such files after the move, which `just links`
  fails. It also says moving is optional, and that a host which runs the kit from a clone keeps it
  at the root.
- The paragraph after changing an answer in `docs/maintaining.md` is separate again from the code
  block or paragraph before it, and its `restricted_crates` example says each list names every
  crate that may reach the package, such as a UI crate beside the main one.
- With a `release` answer that names its own files, `docs/install.md` covers a release file that is
  a bare program again, says to make one executable on Linux or macOS, and says to install the new
  release unless the program updates itself; the README's license sentence says `just notices` is
  for a build from source.
- The description wraps at 100 columns in `README.md` and `CONTRIBUTING.md`.

## v0.17.3

### Fixed

- `just ci`, `just policy` and the other recipes that install `trellis-policy` no longer print
  cargo's advice to add its directory to `PATH`, which the justfile never needs, or rustup's note
  that the toolchain file overrode the default. An install that fails still prints cargo's error.
- `just deny` on a project whose dependencies don't use every license `deny.toml` allows no longer
  prints a `license-not-encountered` warning for each. The allowed licenses are the same.
- `just --list` describes the test recipe, `just setup-github` in a private repository prints the
  ruleset line only once the ruleset is set, and `just stale-licenses` words a single entry as
  one.
- A service's `CONTRIBUTING.md` names Docker among what to install, lists `just image`, and says
  that `just image` builds this machine's architecture only, that a local
  `podman build --platform` for another one can reuse the host's base layers, and that CI's Buildx
  builds each architecture properly.
- `CONTRIBUTING.md` says how to let a banned crate in through the one dependency that needs it,
  with cargo-deny's `wrappers` in a rules pull request; with a web UI, which pull request goes
  first for a tsconfig `types` entry; and, for a Windows GUI binary, when `--version` prints.
- The generated `docs/maintaining.md`:
  - says an `image.env` or `release.env` value is a string, quoted when YAML would read it as a
    number, a boolean, a date or null, as do the questions' help and the v0.16.0 notes below;
  - mentions attestation only for a public project;
  - labels its example `release` answer as a starter, not the project's own;
  - says the Web UI's rules pull request may have to come first when the app trips a check only
    a rule can settle;
  - has the first release's changelog step list the commits that changed only a root `deploy/`,
    and says how to list them for each later release, whose notes leave them out too.
- With a `release` answer that names its own files, the README, `docs/install.md`, the `notices`
  recipe and the `about.toml` header no longer promise a `PATH` install or notices in the archive
  that `release/package.sh` decides.
- The description question asks for a product name in CamelCase in backticks, which clippy's
  `doc_markdown` otherwise rejects in the generated docs.
- `from_without_constructor`'s documentation silences it with `expect` and a reason, as the rules
  ask.
- The generated `CONTRIBUTING.md`, `docs/` pages and workflow comments wrap at 100 columns, with
  no short lines left by the answers' conditions.
- A new web UI's `tsconfig.json` sets `"jsx": "react-jsx"`, so a React app's `.tsx` files check
  without an edit, and `.editorconfig` gives `bun.lock` the two-space indent Bun writes. An update
  leaves an existing web UI's `tsconfig.json` as it is.

## v0.17.2

### Added

- A service's or binary's deploy kit can live in `crates/<crate>/deploy/`, inside the crate it
  deploys, as well as in the root `deploy/`. release-plz counts only commits under a crate's own
  directory, so a change to a root kit alone never opened a release, and the kit's fix waited for
  the crate's next change. A kit in the crate releases with it. `just policy` checks its scripts
  with shellcheck as it does the root kit's, each kit in a copy of its own, and
  `just rule-changes` classes its files the same way. The generated `docs/maintaining.md` says how to
  move the root kit there in one rules pull request. Its files must move unchanged except those
  that are rules by their names, such as a `*.just` module or an `action.yml`, which the same pull
  request may fix along with the references to the kit's path. Code that names `deploy/` or
  climbs out of the kit with `..` is fixed in a code pull request right after, since the kit sits
  two directories deeper. A library keeps its kit in the root `deploy/`, since a crate's package
  would upload a kit inside it. A root kit stays accepted, with no warning. Until it moves, a
  change to a root kit alone ships with the crate's next release, and its owner adds the change's
  line to that release's notes by hand.
- A project with a web UI can accept a license for one npm package, such as `OFL-1.1` for a font,
  in the new `web-licenses.toml`, a rule file. Each `[[package]]` entry names the package exactly,
  the SPDX licenses accepted for it and a reason, and covers every installed version of that name.
  `just notices` judges each npm package by `accepted` in `about.toml` together with its own
  entry, and passes an entry for a package not yet installed, so the rules pull request goes
  first, as for a crate. `just stale-licenses`, run weekly by the Advisories workflow, fails on an
  entry whose package is gone. The file isn't part of `about.toml` because cargo-about reads every
  table there as a crate's settings. A project without a web UI gets no file.

## v0.17.1

### Added

- `restricted_crates` in `[workspace.metadata.policy]`, which keeps a package away from the
  workspace crates that don't need it, such as a UI toolkit from a protocol crate that must build
  without one. Each key is a package name, such as `gpui`, a name prefix ending in `*`, such as
  `gpui-*`, or a source, such as `git+https://github.com/zed-industries/zed`. It maps to the
  crates that may depend on that package, directly or through any other package. `just policy`
  fails every other crate that reaches it, with the path, and fails a key that lists crates but
  matches no package. A key with an empty list bans the package, even before any crate depends on
  it. The generated `docs/maintaining.md` gains a section, "Keep a package away from some
  crates", that says what counts. A project without the setting restricts nothing.

### Fixed

- A service's release tags its image only once the image is attested, signed and verified. It
  pushed the image with its version tag first, so when Sigstore's transparency log failed, as it
  did for a while on 22 November, the version tag stayed on an unsigned image, and re-running the
  failed job rebuilt the image and moved the tag to a new digest. The image is now pushed by its
  digest alone and tagged with its version, minor and `latest` in one step at the end, so no tag
  names an image that isn't signed.
- Attesting a release, of a service's image or a binary's archives, tries three times, a minute
  and then three minutes apart, and so do signing and verifying the image, since Sigstore's
  transparency log fails at times. A release that failed only there now passes on its own.
- The generated `docs/maintaining.md` says that in CI `.github/setup-build.sh` runs before `just`
  and the pinned toolchains are installed, so the script can't use either.

## v0.17.0

### Action required in projects

- **A deploy kit in `deploy/` becomes code, and `just policy` checks its scripts with shellcheck.**
  Files under the root `deploy/` now count as code in `just rule-changes`, so a kit change lands
  with the code change it needs. Files that are rules by their names stay rules there: a
  `justfile` or `*.just` module, an `action.yml`, `.gitignore`, `.ignore`, `bunfig.toml`,
  `.npmrc`, `build.rs`, TypeScript settings files, agent instruction files and tool configuration
  files. `just policy` runs shellcheck 0.11.0 on every script there and on the files they source,
  in a copy of `deploy/` alone. A script is a file that ends in `.sh`, `.bash`, `.dash`, `.ksh` or
  `.bats`, starts with a `#!` line for `sh`, `bash`, `dash`, `ksh`, `ash` or `bats`, or sets its
  shell with a `# shellcheck shell=<shell>` line. Container files, unit files, a `Caddyfile` and
  other files are left alone. shellcheck reads no `.shellcheckrc` and no `SHELLCHECK_OPTS`, and a
  finding in a host file a script sources, such as `/etc/os-release`, isn't reported.

  A project that already has `deploy/` should expect the update's pull request to fail
  `just policy` until its scripts pass. On the update's branch, run `just policy`, then fix what
  it names in a code pull request, before or after the update, since the update's own pull request
  is a rules change. These are refused:

  - every shellcheck finding not silenced by a `# shellcheck disable=SC<code> # <reason>` line
    as close above it as shellcheck takes a directive. `just policy` asks shellcheck whether a
    directive closer to the finding would silence it alone, so a directive above a function, a
    block, a `. ./file` line or before the first command is reported at each finding it hides
    further down, even with another directive for the code between them. Where shellcheck takes
    no closer one, such as after a `|`, `&&` or `||`, inside `[[ ]]`, an array or a heredoc, above
    a `case` pattern or above the `done` that ends a loop, the directive passes;
  - a directive with no reason, or one that disables anything but codes, such as `all` or a range;
  - a directive that disables a parse check, SC1000 to SC1999, other than SC1090 and SC1091;
  - a directive after code on its line, or spelled with a space other than an ASCII space or tab;
  - `shell=` in a file with a `#!` line;
  - `source=` or `source-path=` that leaves `deploy/`, such as `source=/dev/null`. A file outside
    the kit that a script sources is reported as missing (SC1091), which a directive with a
    reason may silence;
  - any directive key but `disable`, `enable`, `shell`, `source` and `source-path`;
  - a symbolic link in `deploy/`, and a file that sources a kit file by its absolute path in the
    checkout, which shellcheck would read there instead of in the kit's copy.

  Known limits:
  - A script with no extension, no `#!` line and no `shell=` line isn't checked, since a kit's
    container files, units and configuration look the same. Give each script a `#!` line.
  - A library sourced through a path shellcheck can't follow, with SC1090 or SC1091 silenced, is
    checked only if it is a script by itself. Give it a `.sh` name or a `shell=` line.
  - A directive above a `case` covers its pattern lines, one-line bodies included, since
    shellcheck takes no directive above a pattern. Put a body on its own line to silence it alone.
  - The check reads the lines right above a command for the directive, so a deliberately crafted
    script whose string or heredoc ends with a line that reads like one, right above a command,
    can pass for it. Review reads the kit as code.
- **In a project whose `image` or `release` answer sets `env`, sort those lines by hand once.**
  The `ENV` lines of `Containerfile` and the release build's environment in
  `.github/workflows/build-release.yml` now list the names in code-point order, capitals before
  lowercase, as `.copier-answers.yml` stores them. The update keeps a different order as your
  own edit, so on the update's branch, put them in that order, which makes the files trellis's
  render again.
- **In a project generated before this release, pass the new copyright holder to keep the
  license current.** The `author` answer now defaults to `265866`, but a project keeps the author
  it stored, so its `LICENSE` or `LICENSE-MIT` still names the old one. Run
  `uvx copier update --defaults --vcs-ref=:current: --data author=265866` on the update's branch,
  or with the update, and the license and `.copier-answers.yml` move together.

### Changed

- trellis's own `LICENSE` and the template's default `author` name `265866` as the copyright
  holder.

### Fixed

- A binary with `build.setup` runs `.github/setup-build.sh` in CI right after the checkout,
  before the cache is restored. It ran after the restore, so once a project's cache grew large,
  restoring it filled the Linux runner's disk before the script could free space, and every build
  job failed. A project needs nothing beyond the update.
- The example `release` answer in the generated `docs/maintaining.md` names a file for each of
  the project's own targets. It named only Windows, so pasted as written in a project without
  Windows it broke the release build, which fails for a target `files` doesn't list. The advice on
  Git Bash, `iscc`, `MSYS_NO_PATHCONV` and `cygpath` shows only when Windows is a platform.
- An `image` or `release` answer's `env` renders in one order. The first render wrote the names in
  the order they were typed and every later one sorted them, so `copier update` kept the first
  order as the project's own edit.
- `non_exhaustive_wildcard` counts a variant a `match` names through a type alias or `Self::`,
  such as `KindAlias::Empty`, so it no longer asks for a variant the match already names, and it
  checks a match that names its variants only that way. `foreign_doc_hidden` reports a hidden
  variant or associated constant of another crate reached that way in a pattern, a range
  pattern's ends included.
- The Web UI guide in the generated `docs/maintaining.md` writes `bun.lock` with
  `bun install --save-text-lockfile --lockfile-only`, the command `just web-install` names when
  it's missing, so it writes the text lockfile whatever the user's Bun settings say.
- The generated `docs/maintaining.md` says to add the other crates' commits to the first
  release's `CHANGELOG.md` by hand. release-plz takes in the commits of the crates
  `changelog_include` lists only after a release tag, so a project's first release left out every
  commit, of any type, that changed only a crate other than the main package. "Each release" gives
  the command that lists them and the heading each goes under; later releases need no edit.

## v0.16.1

### Fixed

- `non_exhaustive_wildcard` no longer crashes rustc on a `match` that holds a struct's pattern,
  such as axum's `Ok(Path(value))` or a local unit struct in `Err(TooDeep)`. `just dylint` failed
  with "internal compiler error: … get_adt_def called on a non-ADT", naming the module that holds
  the struct. A tuple or unit struct's pattern names its constructor, whose parent is the struct,
  and the lint took that struct for a variant and read its parent, the module, as the enum. Only a
  variant's constructor counts now. The crash was there since the lint was added, so every earlier
  version has it too. The first `just dylint` after this update rebuilds the lints once.

## v0.16.0

### Action required in projects

- **Remove the entries in `about.toml` for crates your dependencies no longer bring in.** The
  weekly Advisories workflow now also runs `just stale-licenses`, which fails on an entry for a
  crate the dependency graph doesn't hold. On the update's branch, run `just stale-licenses`; it
  names each one. Remove each, and its exception in `deny.toml`, in the update's pull request,
  unless the code pull request that adds its crate is still open. A library has no `about.toml`
  and is not affected.
- **In a binary whose workflows you edited to build for glibc, install system packages or raise
  the build timeout, move those edits to the new `build` answer.** Run
  `uvx copier update --defaults --data 'build={libc: gnu, setup: true, timeout: 90}'`, keeping
  the keys you need, and resolve `.github/workflows/ci.yml` and `build-release.yml` to trellis's
  version, keeping none of your own lines. The update writes a starter `.github/setup-build.sh`
  that installs nothing, or keeps one you wrote first; put in it what your edited steps did, such
  as the `apt-get install` of the libraries GTK or GPUI link, freeing disk space and the macOS
  Metal Toolchain download, keyed on `RUNNER_OS`. All of it lands in the update's pull request. A
  binary that didn't edit its workflows needs nothing: the answer defaults to `{}`, which keeps
  musl, no setup and 60 minutes.
- **In a service whose `Containerfile` you edited to add environment defaults, a working
  directory, ports or files, move those edits to the new `image` answer.** First, in a code pull
  request, put the files the image adds under `crates/<crate>/image/` at their paths below the
  image's root, with notices under `crates/<crate>/image/usr/share/doc/<project>/`. They are data:
  none may be a link or an ELF program or library, none stays executable, and they go under
  `/usr/share` or a directory of their own, such as `/app`, never in one the base image keeps. Then
  run the update with the answer set, such as
  `uvx copier update --defaults --data 'image={env: {HOST: 0.0.0.0, PORT: "8740"}, workdir: /app, expose: [8740], files: true}'`,
  quoting each env value that YAML would read as a number, a boolean, a date or null, and resolve
  `Containerfile` to trellis's version, keeping none of your own lines. A service that didn't edit
  its `Containerfile` needs nothing: the answer defaults to `{}`, which changes nothing in the
  image.
- **In a binary whose release workflows you edited to name its own release files, build an
  installer, change the checksums file's name or set build variables, move those edits to the new
  `release` answer.** Write `release/package.sh`, which gets `TARGET`, `VERSION`, `BINARY`,
  `NOTICES` and `DIST` and must write exactly the files the answer names for its target to
  `DIST`, as the generated `docs/maintaining.md` says. Then run the update with the answer, such
  as
  `uvx copier update --defaults --data 'release={name: Arcwise, checksums: SHA256SUMS.txt, files: {x86_64-pc-windows-msvc: ["arcwise-{version}-x64-setup.exe", "arcwise-{version}-x64.zip"]}}'`,
  and resolve `.github/workflows/build-release.yml` and `release.yml` to trellis's version,
  keeping none of your own lines. The script and the answer land in the update's pull request. A
  binary that didn't edit its release workflows needs nothing: the answer defaults to `{}`, which
  keeps trellis's archives and `SHA256SUMS`.
- **In a binary that added a web UI by hand, move it to the `web_ui` answer.** `web_ui` is now
  asked of binaries too, with the same recipes, CI steps, Renovate rules and `<CRATE>_WEB_DIR` as
  a service. A binary's release build then builds the UI with the pinned Bun and each archive
  carries it as `web/` beside the program, with its notices in `THIRD-PARTY-LICENSES-WEB.txt`.
  Land the app in `crates/<crate>/web` in a code pull request first, as "Web UI" under "Change an
  answer" in the generated `docs/maintaining.md` says, then run
  `uvx copier update --defaults --data web_ui=true` and resolve the files you had edited for it
  to trellis's version. A binary that has no web UI needs nothing: the update records
  `web_ui: false` without asking.

### Added

- A binary's `build` answer: `libc: gnu` builds and releases for Linux with glibc, for a program
  that links system libraries musl can't, such as GTK, WebKitGTK or a GPUI app's Vulkan and
  Wayland stack; `setup: true` runs the project's `.github/setup-build.sh` in CI's build jobs and
  the release's, on every runner, and `just actionlint` shellchecks it; `timeout` raises those
  jobs' limit from 60 minutes. The generated `docs/install.md` says which systems a glibc release
  runs on.
- A service's `image` answer: `env` (environment defaults), `workdir`, `expose` (ports) and
  `files: true`, which copies `crates/<crate>/image/` onto the image's root, owned by root,
  readable by the image's user and executable by none, under the binary and trellis's license
  files. The image stays distroless and nonroot.
- `web_ui` for a binary, whose release archives carry the built UI.
- A binary's `release` answer: `files` names each target's release files, which the project's
  `release/package.sh` writes and the release build checks, attests and publishes in place of
  trellis's archive; `checksums` names the checksums file, `name` starts the release's title, and
  `env` sets variables for the release's build only. The generated docs list the names.
- The generated `docs/maintaining.md` gains an "Extend what trellis generates" section that lists
  these.

### Fixed

- A rules pull request can accept a license for one crate before the code pull request that adds
  the crate. `just notices` failed on the entry, since cargo-about warns about an entry for a crate
  the dependency graph doesn't hold and the recipe fails on any output, while the code pull request
  can't change `about.toml`, a rule, so no order worked. `just notices` now lets that one warning
  through, and `just stale-licenses`, which the weekly Advisories workflow runs on `main`, fails on
  an entry whose crate has left the graph, so a stale entry is still caught. Any other output, a
  clarification that no longer applies included, still fails `just notices`. The generated
  CONTRIBUTING.md's "Send a change" gives the order.
- After an update moves the trellis commit, a local `just dylint` builds the lints at the new
  commit. cargo-dylint kept the library it built from the old one, so a local run checked with the
  old lints. `just dylint` now records the commit in `target/dylint/trellis-rev` and deletes
  `target/dylint/libraries` when the commit changes, and CI caches the record with the library.
  The first `just dylint` after this update rebuilds the lints once.

## v0.15.1

### Fixed

- `foreign_doc_hidden` no longer flags every path into a crate that hides its own root from its
  docs, as Microsoft's `windows` and `windows-sys` crates do with
  `#![cfg_attr(not(feature = "docs"), doc(hidden))]`. Every `use windows::...` failed
  `just dylint`. A crate's root now counts as documented, and each item and module under it is
  still checked on its own, so a hidden one inside such a crate is still flagged.
- `foreign_doc_hidden` no longer flags a thiserror message that is only a positional
  placeholder, such as `#[error("{0}")]`. thiserror writes `AsDisplay::as_display` for the field
  at the message's span, and the lint read a string with no identifier in it as one that could
  spell any path, so it took the call for code the caller wrote. `#[error("text: {0}")]` and
  `#[error("{name}")]` already passed.
- `just check-github` in a private repository whose plan can't protect `main` reports `main`'s
  protection as unavailable again, as `docs/maintaining.md` says, instead of "wrong". On an HTTP
  error, `gh api` writes GitHub's JSON body to stdout even with `--jq`, and the recipe read that
  body as the ruleset's ID and enforcement, so `just check-github` could never pass there.

## v0.15.0

### Action required in projects

- **In a service with a web UI, commit a text `bun.lock`.** `just web-install` and the image's
  build now fail when the web UI's directory has no `bun.lock`. Through v0.13.1 the image's build
  already failed without the file, because its copy step named it. v0.14.0 copies the web UI's
  whole directory instead, and under it a web UI with only a binary `bun.lockb` passed every check.
  One with no lockfile at all still failed `just deny`, whose `bun audit` needs a lockfile, though
  `bun install --frozen-lockfile` itself passes without one and then picks the versions itself.
  Before the update, if the web UI's directory has a `bun.lockb` and no `bun.lock`, run
  `bun install --save-text-lockfile --lockfile-only` there and commit the change in a code pull
  request. That writes `bun.lock` with the same versions and removes `bun.lockb`. A project
  generated from trellis has a `bun.lock`, and one without a web UI is not affected.

## v0.14.0

### Action required in projects

- **In a service with a web UI, make sure no package provides a `bun` command.** `just web-install`
  now fails when a `node_modules/.bin`, in `crates/<crate>/web` or in a directory above it, holds a
  `bun` or `bunx` command, and the image's build fails when the web UI's own `node_modules/.bin`
  holds one. Every recipe that checks or builds the web UI runs `web-install` first, so `just ci`,
  `just notices`, `just image` and the release's builds fail too. `bun run` finds a script's
  commands there before the Bun the project pins, so a `build` script that calls `bun build` runs
  on that Bun instead, in CI and in the image, and until now nothing noticed. The npm `bun` package
  provides both commands. Bun 1.4.3 and older install it for a package that names `bun` as a peer
  dependency, such as `bun-plugin-tailwind`, and write it into `bun.lock`. Bun 1.4.4 leaves that
  peer out of a new lockfile but keeps one an older Bun wrote, and keeps the package in
  `node_modules` once it is there. Before the update, run `bun why bun` in the web UI's directory.
  When it prints `error: No packages matching 'bun' found in lockfile`, the lockfile is fine. When
  it names a package that asks for `bun` only as a peer, delete `bun.lock` and `node_modules` and
  run `bun install` with Bun 1.4.4, in a code pull request. That also moves every other package to
  the newest version its range allows, so read the lockfile's diff. When a package depends on `bun`
  outright, run `bun remove` with the name of the web UI's own dependency that leads to it, in a
  code pull request too. In every other clone, delete the web UI's `node_modules` after you pull
  that change, since Bun keeps the package there. If `just web-install` then names a
  `node_modules/.bin` in a directory above the web UI, delete that `node_modules`. After the
  update, the project's CONTRIBUTING.md lists these steps under Set up. A project without a web UI
  is not affected.

### Changed

- A service image's web stage copies the web UI's whole directory before
  `bun install --frozen-lockfile`, so the image's install reads the app's `bunfig.toml` and
  `.npmrc`, as `just web-install` does. Before, it copied only `package.json` and `bun.lock` first.
  The image could then install other packages than CI from the same lockfile: with
  `[install] peer = false`, CI left a peer out and the image installed it. The final image gets no
  new files. If those files hold a setting the image's build can't meet, such as a registry it
  can't reach, the image's install now fails where it used to ignore the setting. A cached local
  `just image` now runs the install again whenever a file in the web UI changes.

## v0.13.1

### Changed

- CI caches the custom lints' library and driver on every row, not only the Linux ones, so a
  project with no Linux row now gets the cache too. With the cache restored, the `just dylint` step
  took 4 s on `macos-26`, 11 s on `windows-2025` and 14 s on `windows-11-arm`, in one run of each.
  Without it, that step took 143 to 152 s on `macos-26`, 162 to 229 s on `windows-2025` and 175 to
  183 s on `windows-11-arm`, over three runs of each. The update moves the pinned lints commit,
  which the cache's key holds. So on every row, the update's own pull request and the first run on
  `main` after it build the library and driver as before, and that run on `main` saves them. The
  project's own crates are still linted from scratch on every run. It comes with the update and
  needs no action.

## v0.13.0

### Action required in projects

- **Remove every git submodule before the update.** `just policy` now fails a git submodule, or an
  untracked git repository that `git add` would make one, anywhere in the repository, not only in
  or above a crate, where v0.9.0 already refused one. A diff shows only a submodule's commit, so a
  checkout that initializes one holds files no check or review read, such as a `nextest.toml` that
  runs no tests. CI's checkout leaves submodules out, so only such a checkout was affected. A
  project generated from trellis has none. Before the update, run `git rm <path>` for each one,
  which drops it and its entry in `.gitmodules`, in a rules pull request. To keep its files, copy
  them in at that path, in the same pull request when none of them is code, or else the code
  files (any `.rs` file) in a code pull request after it. Copied files then go through the checks
  like any other file: a page under `docs/` needs a link from a page in the directory above it,
  or from the README's `## Documentation` section when it sits directly in `docs/`, and must open
  with its title and a paragraph. A nested tool settings file, such as a `.gitattributes`, fails.
  Or depend on the repository through Cargo as a git dependency: add its URL to `allow-git` under
  `[sources]` in `deny.toml` in a rules pull request, then the dependency in a code pull request.
  In any other clone that initialized the submodule, the pull that removes it leaves its
  directory, with its `.git`, on disk, and `just policy` fails it. Delete that directory before
  you pull, and always before you pull a copy of its files, which git otherwise refuses to
  overwrite. An untracked repository you keep on disk, such as a clone, goes in `.gitignore`,
  which is a rules pull request too, or in `.git/info/exclude`, which needs none.

### Changed

- The message for another git repository in a project says that a Cargo git dependency needs its
  URL under `allow-git` in `deny.toml`, since the template's `deny.toml` denies an unknown git
  source.

## v0.12.0

### Action required in projects

- **Keep only line-ending settings in the root `.gitattributes`.** `just policy` now fails a root
  `.gitattributes` that sets any attribute but `text`, `-text`, `text=auto` and `eol=lf`, or that
  defines an attribute macro (an `[attr]` line), in the working tree or in git's index. It also
  fails one that is a symbolic link or holds a NUL byte. Other attributes can make a checkout hold
  other bytes than the diff showed. `working-tree-encoding` can turn characters in a comment of a
  `tsconfig.json` into a live setting, and `ident` and `filter` rewrite a file on checkout. Others,
  such as `-diff`, `binary` and `linguist-generated`, hide a diff from review. A project generated
  from trellis sets only `* text=auto eol=lf`. Before the update, delete every other attribute in
  a rules pull request of its own that commits only `.gitattributes`; `binary` on a file becomes
  `-text`. A file that `filter` (such as Git LFS), `ident` or `working-tree-encoding` rewrote then
  checks out as its blob. In your clone, `git status` lists each such file as changed until
  `git restore <file>` writes the blob back. If a tool needs the bytes it had, commit them in a
  later pull request of that file's kind.
- **Rename any path of the form of a Windows short name.** `just policy` now fails a path with a
  part of that form: at most eight characters that end in `~` and digits, then at most three after
  a dot, in any letter case, such as `cargo~1.tom`, `GITIGN~1` or a directory `notes~1`. On a
  volume that keeps short names, as the system drive of the Windows 11 machine measured did,
  Windows gives a file whose name is longer a second name of that form, as `CARGO~1.TOM` for
  `Cargo.toml`, and opens the file under either name. A checkout there of `Cargo.toml` and
  `cargo~1.tom` holds only `Cargo.toml`, with the other file's contents, and git only warns. A
  `build` key with such a part fails too. A project generated from trellis has none. Before the
  update, rename or delete each one. Under `crates/` that is a code pull request, and for a
  crate's directory it carries the `path` of each dependency on it. A smaller directory there
  that holds a nested `.gitignore`, `.ignore`, `tsconfig.json`, `bunfig.toml` or `.npmrc` moves in
  two: its other files in a code pull request, then those files in a rules pull request. For a
  build script, renaming the file and its `build` key is a rules pull request. Elsewhere it is a
  rules pull request, or neither for a page under `docs/` other than `docs/style.md`.
- **Check that `project_name` has at most 55 characters.** Copier now refuses a longer one, so
  `copier update` stops with `Question "project_name" is required` on such a project, and it
  can't take this or any later update without a shorter name. Past 55 characters rustfmt wraps
  lines of the scaffold that hold the crate's name, so the project failed `just ci` as generated.
- **Run `just check-github` after the update.** It now fails when no repository ruleset named
  `main` exists, when it is disabled or in evaluate mode, when it applies no rule to `main`, when
  anything may bypass it or the account running the check can't read who may, and when it leaves
  the pull request rule or a required check to another ruleset, and it says which. Before, a
  deleted ruleset in a private repository read as "unavailable" and passed, a disabled one read as
  `wrong: main's required checks and rules: "; ", expected ...`, and no version read who may
  bypass the ruleset. If it reports one of these, run `just setup-github`, which sets the ruleset
  back; an unreadable bypass list needs an account with admin rights instead.

### Changed

- When `just policy` reports two paths that macOS reads as one because an accented letter is
  written as one character in one and as a letter and a combining accent in the other, it also
  prints them with each character outside ASCII as its code point. The two looked the same in the
  message, so it didn't say which file to rename.
- `just policy` reads the root `.gitattributes` as git 2.47 does: past a UTF-8 byte order mark,
  with CRLF line endings, a pattern in double quotes as a C string, and `#` as a comment only at
  the start of a line. A `#` after a pattern makes git ignore the whole line, so it fails too, with
  a message that says to put the comment on its own line.
- The message for a path that holds the combining Greek ypogegrammeni (U+0345) says what the
  rule guards against: a file system whose case table maps the character to the letter iota.
  Measured, neither APFS nor the one NTFS volume measured, on Windows 11, does, but an NTFS volume
  compares names by the case table written when it was formatted, so the rule stays.
- `just ci` passes on a new project with a long name. The scaffold's `main.rs`,
  `tests/command_line.rs`, `version_line.rs` and a library's `tests/greeting.rs` bind the crate
  path and the name before they use them, and the usage line names the binary with
  `CARGO_BIN_NAME`. The lists that hold the crate's name in `Cargo.toml`, `dylint.toml` and
  `release-plz.toml` have one item per line. Before, a binary or a service whose name had 13 or
  more characters, or a library whose name had 29 or more, failed `just fmt-check` on the
  untouched project. Every kind is now formatted as generated for a `project_name` of up to 55
  characters. The scaffold under `crates/` reaches an existing project only through
  `copier copy`, so for this fix `copier update` changes only those three settings files.
- CI caches the custom lints' library and driver on its Linux rows. On the first run after the
  lints' commit, their nightly, cargo-dylint or the runner image changes, the build job builds
  them as before and `main` saves them. Every later run restores them, which took the
  `just dylint` step from about 150 s to 6 s on `ubuntu-24.04`. The project's own crates are
  linted from scratch on every run. The macOS and Windows rows are not cached yet, since no run
  measured them. It comes with the update and needs no action.
- `docs/maintaining.md` says what to do when GitHub refuses to merge a crate move. While another
  open pull request changes a file in the moved crate, GitHub refuses to merge whichever lands
  second, and refuses its "Update branch" too. "Rename a crate" now says to merge `origin/main`
  into that branch locally, which follows the move, and push it.
- The notes of v0.8.0, v0.10.0 and v0.11.0 say how to turn the `main` ruleset off for one merge:
  set its enforcement to Disabled, don't delete it, merge only that pull request, then run
  `just setup-github` and `just check-github`. Both ways of turning it off were run on GitHub, and
  `just setup-github` set every rule and required check back after each.

## v0.11.0

### Action required in projects

- **Keep every pair of paths apart on macOS and Windows.** `just policy` now fails two paths in
  the repository that macOS or Windows reads as one, such as `docs/Install.md` beside
  `docs/install.md`, `É.txt` beside `é.txt`, an `é` written as one character beside one written as
  `e` and a combining accent, two crate directories whose names differ only in letter case, or a
  directory spelled `crates` with a long s (U+017F) beside `crates/`. A checkout on a Mac or on
  Windows holds only one of them, so it can build files no check read. A project generated from
  trellis has none. Before the update, delete or rename one of each pair. Under `crates/`, or
  under a `crates` spelled with a long s, that is a code pull request. Elsewhere it is a rules pull
  request, or neither for a page under `docs/` other than `docs/style.md`. Of two crate
  directories that differ only in case, rename one that holds no rule file, such as a `build.rs` or
  a nested `.gitignore`, in a code pull request with the `path` of each dependency on it. Then fix
  its row under Layout in `CONTRIBUTING.md` in a rules pull request. If both hold one,
  `just rule-changes` refuses the rename. For that one merge, set the `main` ruleset's enforcement
  to Disabled in Settings, under Rules and then Rulesets; don't delete it. Merge that pull request
  and nothing else, since nothing protects `main` meanwhile. Then run `just setup-github` and
  check that `just check-github` reports `ok: main's required checks and rules`.
- **Rename any path that holds U+0345.** `just policy` now fails a path that holds the combining
  Greek ypogegrammeni (U+0345), which a file system whose case table maps it to the letter iota
  could read as another path. A project generated from trellis has none. Before the update,
  rename or delete it, in a code pull request under `crates/` and a rules pull request elsewhere.
- **Give every crate directory a name Windows reads as written.** `just policy` now fails a
  `crates/<name>` whose name ends in a dot or a space, or holds a `:` or a `\`. A project
  generated from trellis has none. Under the checker before this update, every path in such a
  directory is a rule and every path in the renamed one is code, so the rename always mixes them.
  If no crate depends on it and it has no build script, delete the directory in a rules pull
  request, leaving its entries in `internal_dependencies` and in `changelog_include` of
  `release-plz.toml`. Add it back under a plain name in a code pull request, without any nested
  `.gitignore`, `.ignore`, `tsconfig.json`, `bunfig.toml` or `.npmrc`. Then add those files back,
  and change its row under Layout in `CONTRIBUTING.md`, in a rules pull request. Otherwise,
  before the update, set the `main` ruleset's enforcement to Disabled in Settings, under Rules and
  then Rulesets, for the one merge that renames it and fixes each dependency's `path`; don't
  delete the ruleset. Merge that pull request and nothing else, since nothing protects `main`
  meanwhile. Then run `just setup-github` and check that `just check-github` reports
  `ok: main's required checks and rules`.
- **Point each TypeScript settings file only at other settings files.** Every `.json` file whose
  name starts with `tsconfig`, such as `tsconfig.base.json` or Vite's `tsconfig.app.json`, is now
  a rule wherever it sits. `just policy` fails one whose `extends` or `references` names anything
  but another such file in the repository, by a path that starts with `./` or `../`, holds no `\`
  and stays outside `node_modules`. A `references` path may also name a directory that holds a
  `tsconfig.json`. A package such as `@tsconfig/strictest` fails too, as does a settings file that
  is a symbolic link or that TypeScript could read otherwise. A file TypeScript could read
  otherwise is one that isn't JSON with comments and trailing commas in UTF-8, such as one with
  single-quoted strings or unquoted keys, or one that holds a lone carriage return, U+0085,
  U+2028 or U+2029, a block comment never closed, a comma with nothing before it, or a key given
  twice. A project generated from trellis has none of these. Before the update, fix them under
  the checker you have, which counts only a file named `tsconfig.json` as a rule. For a
  `tsconfig.json` under `crates/`, copy the file `extends` names, or the `compilerOptions` of the
  package it names, to a `tsconfig.base.json` beside it in a code pull request. Point `extends`
  at the copy in a rules pull request, then delete the old file in a code pull request. Keep the
  copy beside the `tsconfig.json`, because TypeScript reads `include`, `files` and the other paths
  in a settings file relative to that file. For a settings file under `crates/` with another
  name, such as `tsconfig.app.json`, copy and point in one code pull request. Outside `crates/`
  the old file is a rule already, so rename it and point `extends` at it in one rules pull
  request. Fix a settings file's syntax in a rules pull request for a `tsconfig.json`, and in a
  code pull request for one under `crates/` with another name.

### Changed

- A crate's directory can move in a code pull request. When `crates/<old>` at the base and
  `crates/<new>` at the head hold the same files, byte for byte, with the same attributes, and no
  other directory is in the way on any file system, `just rule-changes` counts the crate's files as
  neither rules nor code. So a crate with a build script or a nested `.gitignore` can move beside
  the `path` of each dependency on it. Change its row under Layout in `CONTRIBUTING.md` in a rules
  pull request after it. A crate that root files name, as the `justfile`, `Containerfile`,
  `.gitignore` and `.dockerignore` name a service's web UI crate, moves with those files in one
  rules pull request. A file in the crate that reads its own location, such as a build script
  that reads `CARGO_MANIFEST_DIR`, can then do something else, as a code change can already change
  what a listed build script emits. The judgment needs git 2.40 or later. With an older git, a
  move is judged file by file as before.
- `build_script_crates` may name a package that no crate has, so renaming the package of a crate
  with a build script takes three pull requests that each pass: a rules pull request that adds the
  new name beside the old one in `internal_dependencies`, `changelog_include` and
  `build_script_crates`, a code pull request that renames the package, and a rules pull request
  that drops the old name. An entry for a member with no build script still fails. Nothing removes
  a stale entry, and a crate that later takes the name can add a build script in a rules pull
  request without a list line.
- `docs/maintaining.md` says how to rename a crate, which root files name a crate's directory,
  and that renaming the package that carries the project's name still changes rules and code
  together.
- Renaming a crate in the layout trellis generates no longer needs the `main` ruleset turned off.
  That step remains only in the action items above and in those of v0.8.0 and v0.10.0, for
  layouts that `just policy` now refuses and that trellis never generated.

## v0.10.0

### Action required in projects

- **Give every crate directory an ASCII name.** `just policy` now fails a `crates/<name>` whose
  name holds a character outside ASCII. A project generated from trellis has none. Before the
  update, rename the directory and the `path` of each dependency on it in a code pull request,
  then change its row in the Layout table of `CONTRIBUTING.md` in a rules pull request. A crate
  with a build script can't move that way. Its `build.rs`, or the file its `build` key names, is
  a rule and the rest of the crate is code, so `just rule-changes` refuses the move and the
  `main` ruleset has no bypass. Before the update, set the ruleset's enforcement to Disabled in
  Settings, under Rules and then Rulesets, for that one merge; don't delete it. Merge that pull
  request and nothing else, since nothing protects `main` meanwhile. Then run
  `just setup-github` and check that `just check-github` reports
  `ok: main's required checks and rules`.
- **Name a build script in ASCII, with no part that ends in a dot or a space.** `just policy`
  now fails a crate that `build_script_crates` lists when its `build` key holds a character
  outside ASCII, or a part that ends in a dot or a space, which Windows removes from the end.
  Rename the file and the key in a rules pull request before the update.
- **Rename any path Windows reads as another path, before the update.** `just rule-changes` now
  counts a path with a part that ends in a dot or a space, or that holds a `:` or a `\`, as a
  rule, so a pull request that changes one can't also change code. After the update, renaming
  it away changes a rule and code together. Rename it in a code pull request before the update.
  A project generated from trellis has none.

### Changed

- Rules that go by a file's name match nine more characters that macOS reads as ASCII letters: the
  sharp s in either case as `ss`, and the ligatures U+FB00 to U+FB06 as `ff`, `fi`, `fl`, `ffi`,
  `ffl` and `st`. A file whose name spells `rustfmt.toml`, `justfile` or `tsconfig.json` with one
  of them is that file on a Mac. Under `crates/`, `just rule-changes` counted it as code. Now it
  is a rule, and `just policy` fails a tool's settings file or an agent instructions file spelled
  that way, as it fails the plain spelling there.
- `just rule-changes` counts a path that Windows reads as another path as a rule: one with a part
  that ends in a dot or a space, or that holds a `:` or a `\`. Git for Windows refuses to check
  such a path out while its `core.protectNTFS` setting is on, as it is by default, but the path
  still reaches every other checkout.
- `just policy` fails a crate directory whose name isn't ASCII, and a `build` key that isn't ASCII
  on a crate that `build_script_crates` lists. File systems disagree on which non-ASCII names are
  one name, so no check can tell which files they are everywhere. It also fails a `build` key
  with a part that ends in a dot or a space, which names another file on Windows.

## v0.9.0

### Action required in projects

- **Remove any git submodule under `crates/` before the update.** `just policy` now fails a git
  submodule, or an untracked git repository that `git add` would make one, under `crates/` or in
  or above a crate's directory. Copy the files you need into the repository, or depend on the
  repository through Cargo as a git dependency. A project generated from trellis has none. The
  checker your project pins until the update counts a submodule under `crates/` as code and
  `.gitmodules` as a rule, so removing both in one pull request fails `just rule-changes`. Remove
  the submodule in a code pull request with `git rm --cached <path>`, which leaves `.gitmodules`
  as it is, then drop its entry from `.gitmodules` in a rules pull request. `git rm --cached`
  leaves the submodule's files on your disk with their `.git`. Delete that `.git`, or the whole
  directory, or `just policy` fails it as an untracked git repository.
- **Keep a build script in its crate's directory.** `just policy` now fails a crate that
  `build_script_crates` lists when its `build` key names a file outside the crate's directory,
  such as `build = "../../tools/gen.rs"`, or holds a `\`. Move the file into the crate and write
  the path with `/`.

### Changed

- `just policy` fails a git submodule, or an untracked git repository, under `crates/`. It lists
  files through git, which shows none of a submodule's files, and `just rule-changes` counted a
  submodule under `crates/` as code. So a submodule could hold a crate whose build script,
  manifest and tool settings changed with no rule seeing them.
- `just rule-changes` counts a git submodule as a rule wherever it sits, so moving one to another
  commit can't land beside code. It counted one under `crates/` as code, whatever the new commit
  changed inside it. It reads the move even when `.gitmodules` or your git settings tell
  `git diff` to ignore submodules.
- `just policy` fails a crate in `build_script_crates` whose `build` key leaves the crate's
  directory. Outside it, the path could pass through a symbolic link back to one of the crate's
  modules, and a change to that module would then change the build script as code. It also fails a
  `build` key that holds a `\`, which names one file on Windows and another elsewhere.
- `just docs` and the doctests fail on a rustdoc warning even when `CARGO_ENCODED_RUSTDOCFLAGS` is
  set in your shell. Cargo reads that variable before `RUSTDOCFLAGS`, so setting it, even empty,
  turned the errors back into warnings. The justfile now exports the flag through it. CI never
  set it.

## v0.8.0

### Action required in projects

- **Run `just install-tools` after the update, then `cargo clean` once.** CI and `install-tools`
  now pin cargo-dylint and dylint-link 6.4.0. With 6.3.0 installed, `just dylint` can pass on your
  machine with lint violations present, after any run of the lints without `-D warnings`. A check
  that 6.3.0 cached stays cached after the upgrade until the crate's sources change, which is what
  the `cargo clean` clears.
- **Inherit the workspace license in every crate.** When the root `Cargo.toml` has
  `[workspace.package] license`, `just policy` now fails a crate whose `[package]` lacks
  `license.workspace = true` or sets a license of its own. Generated crates have the line, unless
  the project was generated with license `none` and licensed later. Add it to any crate without
  it, in a code pull request before the update, since the rule-change check of the update's pull
  request still runs the old checker.
- **Keep every crate in `crates/<name>`.** `just policy` now fails a workspace member outside
  `crates/<name>`, such as `crates/a/b` or a path dependency outside `crates/`. It also fails a
  `crates/<name>` or `crates` that is a symbolic link, and a package in `crates/<name>` that isn't
  a member. A project trellis generated already has this layout. If you added a crate elsewhere,
  moving it changes rules and code in one pull request, which `just rule-changes` refuses and the
  `main` ruleset has no bypass for. Before the update, set the ruleset's enforcement to Disabled
  in Settings, under Rules and then Rulesets, for that one merge; don't delete it. Merge that pull
  request and nothing else, since nothing protects `main` meanwhile. Then run
  `just setup-github` and check that `just check-github` reports
  `ok: main's required checks and rules`.
- **Land nested settings files as rules.** A `.gitignore`, `.ignore`, `tsconfig.json`,
  `bunfig.toml` or `.npmrc` anywhere in the repository, such as a web UI's `tsconfig.json`, is now
  a rule, so a pull request that changes one can't also change code.
- **Install shellcheck, if you haven't.** `just actionlint`, and so `just ci`, now fails without
  it. The Set up section of `CONTRIBUTING.md` names the version.

### Changed

- A new project's first `just ci` passes before its GitHub repository exists. `just rule-changes`
  compares with `origin/main`, which doesn't exist until the first push, so it failed with
  `Not a valid object name origin/main` and trellis's README put creating the repository, setting
  it up and pushing ahead of any local check. It now says there is nothing to compare yet and passes
  when its base isn't a commit and the repository has no remote-tracking branches, as with no
  remote or one that nothing was pushed to. Once any remote branch exists, an unknown base still
  fails. trellis's README and the steps Copier prints install the tools and run `just ci` before
  "Before the first push", and the README's generation command pins the Copier version trellis is
  tested with.
- `just dylint` fails whenever the code holds a lint violation, whatever ran before it. cargo-dylint
  6.3.0 passed the recipe's `-D warnings` to the compiler without telling cargo, so after a plain
  `cargo dylint` or `just _dylint ""` cargo kept that run's checks, and `just dylint` printed their
  warnings again and passed. cargo-dylint 6.4.0 tells cargo, which reruns the lints when their
  levels change. CI's fresh checkouts weren't affected; a local `just ci` was. The recipe is
  unchanged. 6.4.0 also has a download for Windows, so CI's Windows jobs install it in seconds
  instead of building it for about four minutes.
- `trellis-policy check` reads `path = "..."` as a module's file only in a `path` attribute
  (`#[path = ..]`, `#![path = ..]`) or as an attribute a `cfg_attr` applies, and still finds those
  inside macro arguments and inside other attributes' arguments. A log field such as
  `tracing::info!(path = "/health", "served")`, a named `format!` argument called `path`,
  `#[utoipa::path(get, path = "/users")]` or askama's `#[template(path = "hello.html")]` no
  longer fails `member_sources`.
- A `[[bench]]` may set `harness = false`, which Criterion and divan need. `just test` runs no
  bench, and `just lint` and `just dylint` still check it. `harness` stays rejected on `[lib]`,
  `[[bin]]`, `[[test]]` and `[[example]]`, and `crate-type` stays rejected.
- `trellis-policy rule-changes` no longer counts a `build.rs` below a crate's `src/`, `tests/`,
  `benches/` or `examples/` as a build script. A module named `build`, such as
  `crates/<name>/src/build.rs`, or a test named `tests/build.rs` is code, so it lands with the
  code that uses it. That holds only while the crate's directory holds no `Cargo.toml` other than
  its own, anywhere below it and in any letter case, before or after the change, since a package
  nested there runs its `build.rs` as a build script. Every other `build.rs` is still a rule, and
  so is the file a crate's `build` key names, such as `build = "gen.rs"`. The modules a build
  script reads stay code.
- `trellis-policy rule-changes` counts a crate's `[package] license` as a rule setting, beside
  `build` and `[build-dependencies]`, so the pull request that changes the license answer to or
  from `none` carries each crate's line and stays a rule change.
- An image under `docs/` (`png`, `svg`, `jpg`, `jpeg`, `gif` or `webp`) is neither a rule nor code,
  like the pages, so a page and its picture land together with code. Other files no list knows
  are still rules. A web UI's `package.json`, its scripts and its sources stay code, and the
  generated `CONTRIBUTING.md` says so.
- When a local `just rule-changes` lists an untracked file that is a rule only because no list
  knows it, such as a new `.envrc`, it says so and how to fix it:
  `.envrc (untracked; commit it in a rules pull request, or ignore it in .git/info/exclude)`.
  The file still counts.
- `copier update --data publish_crate=true` on a library with no license now refuses until you
  also pass a license, such as `--data license=MIT`. Before, it switched the license answer to MIT
  and wrote MIT license files without asking. `copier update --data visibility=private` on a
  published library now refuses until you also pass `--data publish_crate=false`. Before, it
  turned publishing off and deleted the crate's license files without asking, though v0.3.0's
  notes said it refused. Both refusals hold whether the answers come from `--data` or
  `--data-file`, and an answer you don't pass is never changed to get past them.
- "Change an answer" in `docs/maintaining.md` says, per answer, what an update can and can't do.
  It records a new `project_name` or `kind` and rewrites the files outside `crates/`, but the
  crates keep their names and scaffold. A new `description` reaches the README, `CONTRIBUTING.md`
  and a service's `Containerfile` label, not the crates. A license to or from `none` needs each
  crate's line in the same pull request. Turning on a service's `web_ui` needs the app landed
  first in a code pull request, with its `bun.lock` from `bun install --lockfile-only` and without
  its `tsconfig.json`, which goes in the update's pull request. Turning it off needs the app's
  `node_modules` and `dist` deleted before the checks. Adding Linux or Windows to a binary or
  library takes the default processors unless you pass `architectures` too.
- `file_named_after_item` no longer names a module after a private helper type. A module of public
  functions with one private struct, such as a `render.rs` holding `pub fn page` and
  `struct Buffer`, is one the Google guide lets you name as desired, and the lint now leaves it
  alone. Only visible types can be a module's primary item.
- `file_named_after_item` and `non_leaf_module_items` take an `expect` with a reason. The guide
  lets a leaf module that isn't about one abstraction be named as desired, and allows a little
  "ties things together" code in a non-leaf module, neither of which a lint can tell. An `expect`
  of `file_named_after_item` goes on the `mod name;` declaration, and one of
  `non_leaf_module_items` on the item it reports. `suppression_policy` rejects an `expect` of
  either on an item with a module beneath it, whose reports it would cover as well; a
  `#[cfg(test)]` module that holds no module may be beneath it.
- `doc_after_attribute` is listed with the lints that take no exception. It reads source text, so
  an `expect` on the item never reached it and failed as unfulfilled; `suppression_policy` now
  says why.
- Lint help texts and docs say only what the code does. `disabled_code` says that a plain
  `cargo test`, and an editor running a module's tests, skip an ignored test, while `just test`
  and CI run it. `impl_into_params` says trellis applies the rule to library APIs too, where a
  parameter whose call-site ergonomics are paramount takes an `expect`. `code_comment` says why
  comments are banned. The `suppression_policy` help for a lint that takes no exception names
  trellis's `template/docs/style.md`.
- A new binary gets `tests/command_line.rs`, which a service already had. It runs the built
  program and checks that `--version` prints the name and the version and exits 0, and that an
  unknown argument exits 2. The core crate's `tests/version_line.rs`, which only restated the
  function, is gone. An update never touches `crates/`, so existing projects keep their tests.
- A published library's release workflow no longer writes its own release-plz config. That step
  handles a crate added or renamed since the last tag, which only git_only mode trips on, and a
  published library doesn't use git_only mode.
- `docs/maintaining.md` says that a pull request merged before the release workflow's Tag job (a
  library's Release job) finishes can get no release pull request until the next push to `main`.
  release-plz doesn't propose the same version again, as the page used to say. It also says
  Renovate opens a trellis update in its weekly run, not as soon as trellis tags. A service's page
  says that an update that only moves the base images' digests publishes no new image; the new
  base images ship with the next release.
- A published library's `docs/stability.md` says its minimum Rust version is the stable Rust the
  release is built and tested with, raised only in a minor release.
- `just actionlint` fails when shellcheck isn't installed. actionlint skipped the workflows' shell
  scripts without a word when shellcheck was missing, so a local `just ci` could pass what CI,
  which installs shellcheck, fails.
- Comments now say what the checks do: the trusted-macro note in `dylint.toml` (the versions are
  the ones trellis's tests pin, and what `just dylint` does and doesn't see after a bump), the
  header of `rule-changes.yml` (any workflow run in the repository can set the status), and the
  comments in `rustfmt.toml` and the `justfile` on what the Google guide asks of rustfmt. No
  setting changed.

## v0.7.2

### Changed

- A service's image makes its license files readable by everyone. The final stage copied them
  with the modes they had in the checkout and from `just notices`, so on a machine whose umask is
  077 they landed as root-owned 0600 files that the image's non-root user couldn't read. Images
  built on CI's runners, whose umask is 022, weren't affected. The build stage now installs them
  with mode 644 into `/licenses`, and the final stage copies that directory. If you edited the
  final stage's `COPY` line for `/usr/share/doc/<name>/`, Copier can leave conflict markers there;
  keep the new `COPY --from=build /licenses/` line, and add any file you copied to the build
  stage's `install` line.

## v0.7.1

### Changed

- `suppression_policy` allows `#[cfg_attr(not(test), expect(dead_code, reason = "..."))]`, so
  private code that only its tests use can land before its first caller. A plain
  `expect(dead_code, ..)` went unmet in the test build, and no other form passed. The predicate
  must be exactly `not(test)`, and the `expect` must name `dead_code` alone. `just policy` counts
  it as a lint expectation, so a rule update's pull request may add or remove it.

## v0.7.0

### Action required in projects

- **Choose the processors a service's image runs on.** Services now get the `architectures`
  question too, with the same defaults: x86-64 and ARM64 for a public repository, x86-64 for a
  private one. So the update makes a public service's release publish one image for
  `linux/amd64` and `linux/arm64`, and its CI test and run the image on ARM64. To keep amd64 only,
  update with `--data 'architectures=[x86_64]'`. To add ARM64 to a private service, such as one
  that runs on a Raspberry Pi, update with `--data 'architectures=[x86_64, aarch64]'`.
- **Build another architecture's libraries in the `Containerfile`.** The build stage now runs on
  the builder's own platform and cross-compiles for each other architecture with Debian's cross
  gcc, so no architecture builds under emulation. If you added a build-stage step that installs a
  C library, such as `libssl-dev`, Copier can leave conflict markers there; install the target
  architecture's version instead, such as `libssl-dev:$TARGETARCH` after
  `dpkg --add-architecture $TARGETARCH`. A crate that finds the library with pkg-config also needs
  `PKG_CONFIG_ALLOW_CROSS=1` and `PKG_CONFIG_PATH` set to the target's Debian directory, such as
  `/usr/lib/aarch64-linux-gnu/pkgconfig`, when it cross-compiles.

### Changed

- The `Containerfile` cross-compiles: its build and web stages run on the builder's platform, and
  the final stage only copies files, so one x86-64 runner builds every architecture's image.
  `just image` still builds for your own machine.
- CI's `Container image` job builds every architecture's image the way the release does and
  uploads them, and a new `Run the image` job starts each one on a runner of its architecture.
- `docs/install.md` names the architectures the image runs on, and `docs/maintaining.md` shows how
  to change a service's architectures.

## v0.6.0

### Action required in projects

- **Choose the processors, or keep ARM64.** A new question, `architectures`, picks x86-64, ARM64
  or both for Linux and Windows; macOS stays Apple silicon only. It defaults to both for a public
  repository and to x86-64 for a private one, whose ARM64 runners draw on the account's Actions
  usage. So the update adds Linux and Windows on ARM64 to a public project's CI and releases. To
  keep x86-64 only, update with `--data 'architectures=[x86_64]'`.
- **Point Linux downloads at the musl archives.** A binary's Linux releases are now built for
  musl and linked statically, as `<name>-<version>-x86_64-unknown-linux-musl.tar.gz`, instead of
  `x86_64-unknown-linux-gnu`. The glibc build needed the glibc of the Ubuntu runner that built it,
  so it didn't start on Alpine or on older distributions such as Debian 11; the musl build runs on
  any Linux. Change any script, package manifest or doc that downloads the Linux archive by name.
  If the binary has released before, the new name breaks a name `docs/stability.md` says no
  release changes, so make its next release a breaking one. release-plz counts only commits under
  `crates/`, which an update never touches, so a `!` on the update's pull request doesn't do it.
  Instead, on the next release pull request's branch, set the next minor version (major from 1.0)
  in the root `Cargo.toml`, `Cargo.lock` and the `CHANGELOG.md` heading, and add an entry that
  says the Linux archive is now `<name>-<version>-x86_64-unknown-linux-musl.tar.gz`, as steps 1
  and 2 of "Each release" in `docs/maintaining.md` describe.
- **Build C code for musl.** A binary's CI now runs its tests and release build for musl on Linux,
  and installs `musl-gcc` for crates that compile C code. If such a crate needs more, such as a
  system library, add it to the musl build.

### Changed

- CI's build jobs are named for their target, such as `Linux on x86-64`, instead of `Ubuntu`,
  `macOS` and `Windows`. `CI passed`, the check `main` requires, is unchanged.
- The build jobs run the tests and the release build for the target a release ships, and the
  `targets` lists in `deny.toml` and `about.toml` follow it.
- `docs/install.md` lists one archive per target, and `CONTRIBUTING.md`'s Platforms section names
  each target.
- The `disabled_code` help no longer says CI builds one target per operating system. It says
  `ci_targets` lists only operating systems, which is why `target_arch` and `target_env` stay
  rejected.

## v0.5.0

### Action required in projects

- **Move your edits out of `AGENTS.md`.** `AGENTS.md` is now a title and a link to
  `CONTRIBUTING.md`, which holds the rules `AGENTS.md` had: the layout table, product boundaries,
  where docs go, the settings a new crate needs, platforms, the code rules, comments, silencing a
  lint and where a rule belongs. If you edited `AGENTS.md`, such as adding a crate's row to its
  layout table, Copier can leave conflict markers there. Take trellis's `AGENTS.md`, and add your
  lines to the matching section of `CONTRIBUTING.md` in the update pull request.
- **Replace a release token that lacks access.** The release workflow's "Update the release PR"
  job now runs `just check-release-token` before release-plz. It fails and says why when the
  `RELEASE_PLZ_TOKEN` secret has expired, been revoked or been mistyped, has no access to the
  repository, belongs to an account that can't push, or can't write contents or pull requests. It
  warns in the token's last 14 days. If the job fails after the update, store a new token with
  `just set-release-token`. `docs/maintaining.md` says which access the token needs, under
  "Before the first push".
- **Stop agents from merging in the agent tool, if you relied on `AGENTS.md` for it.**
  `AGENTS.md` no longer tells agents not to merge pull requests, push to `main` or run
  `just setup-github`. The `main` ruleset still blocks pushes and requires checks, and the owner's
  recipes still need admin rights, but whether an agent may merge is now only the agent tool's
  setting.

### Changed

- `just set-release-token` reads a token without echoing it, runs the same check, and stores the
  secret only if the token passes. `docs/maintaining.md` and the hints `just setup-github` prints
  use it instead of `gh secret set`.
- A service can build a web UI with Bun. A new question, `web_ui`, asked only for services and off
  by default, adds a TypeScript starter in `crates/<crate>/web`; the `web-install`, `web-check`,
  `web-build`, `web-audit` and `web-notices` recipes, with `web-check` and `web-build` in
  `just ci` and `web-audit` in `just deny`; a Bun stage in the `Containerfile` that puts the build
  in `/usr/share/<project>/web` and names it in `<CRATE>_WEB_DIR`; Bun in CI's `Quick checks` and
  `Container image` jobs, the release workflow's image job and the Advisories workflow; and
  Renovate's `bun` manager. The image's license notices also list every installed npm package, and
  fail on a license `about.toml` doesn't accept.
- A project without a web UI renders as before. An update never writes into `crates/`, so an
  existing service that turns `web_ui` on, as "Change an answer" in `docs/maintaining.md` says,
  gets the recipes and CI but brings its own app.
- The before-commit review no longer asks for a fresh-context review subagent. It says to review
  the diff against the checklist in `docs/style.md` and the Code section of `CONTRIBUTING.md`.

## v0.4.0

### Action required in projects

- **Run `just setup-github`, then `just check-github`, on `main` after the update merges.** It
  needs `gh` signed in as an admin of the repository. It applies the settings
  `docs/maintaining.md` describes, which earlier releases left to pasted `gh` commands. If you
  already ran it on the update branch, as the next item asks of some public repositories, running
  it again sets the same values and creates nothing twice.
- **In a public repository without the Actions policy, run `just setup-github` first.** From
  2026-12-02, GitHub runs `pull_request_target` workflows in a public repository only when an
  Actions policy allows them. If you never added the policy that lets `rule-changes.yml` run, as
  earlier releases' `CONTRIBUTING.md` asked, the rule-change check doesn't run from that date on,
  so no pull request, the update included, gets the "Rule changes stand alone" status. Run
  `just setup-github` on the update branch, whose justfile has the recipe, before you open the
  update pull request. If it is already open, edit its title or description afterwards to rerun
  the check.
- **Switch branch protection to the `CI passed` job.** CI now ends with one job, `CI passed`, that
  passes only when every other CI job passed. `main` requires `PR title`, `CI passed` and "Rule
  changes stand alone" instead of each job by name. `just setup-github` makes the switch: it adds
  a ruleset with those checks and removes the checks classic branch protection required.
- **Fix what the new guards report.** CI fails when the visibility answer is public and the
  repository isn't, and the release pull request job fails when the `RELEASE_PLZ_TOKEN` secret is
  empty. Each error says what to do, and `just check-github` reports both.

### Changed

- `docs/maintaining.md` holds the owner's work: setting up the repository, releasing, changing
  an answer, updating trellis and renewing the release token. `CONTRIBUTING.md` keeps what
  contributors need.
- `just install-tools` installs the check tools at the versions CI pins.
- `just setup-github` sets squash merging only, with the pull request's title and description as
  the commit, the `release` label and a ruleset that protects `main`, and in a public repository
  the Actions policy for `rule-changes.yml` and private vulnerability reporting.
  `just check-github` reports each setting as ok or wrong. Copier prints the next steps after it
  generates a project.
- The pull request template drops the boxes for `just ci` passing and for not mixing rules and
  code, which the required `CI passed` and "Rule changes stand alone" checks already enforce.
- A new binary or service answers `--version` and fails on other arguments. A new service's
  `tests/command_line.rs` checks it, and its `AGENTS.md` states the contract that CI's
  `Container image` job relies on. An update leaves `crates/` alone, so the new `main.rs` and test
  reach only new projects. An existing service needs no change: the `Container image` job ran the
  image with `--version` in earlier releases too.
- In a published library, `AGENTS.md` says that a new crate needs a first manual publish and a
  trusted publisher on crates.io, which is the owner's work, and links the steps in
  `docs/maintaining.md`.
- "Update trellis" in `docs/maintaining.md` points to this changelog. It says Copier merges your
  edits to the files it renders, such as a crate's row in `AGENTS.md`, its settings in
  `Cargo.toml` and `release-plz.toml`, and a page's line in `README.md`, and leaves conflict
  markers where trellis changed the same line or one next to it. trellis's update test now covers
  those edits.
- `docs/style.md` notes that its links to trellis's lints and checker show trellis's `main`,
  while a project builds them at the commit `trellis_rev` in its `justfile` names.
- `docs/stability.md` lists the names that stay the same, which users' scripts and verify commands
  depend on. The release steps ask for upgrade notes under each breaking change.
- An update delivers a published crate's `LICENSE` files to follow the license answer, so the
  manual copy step is gone.
- `docs/style.md` holds each rule once, with a new "Silencing a lint" section. `AGENTS.md` and
  `CONTRIBUTING.md` summarize the rules and link to it.
- The binary kind's wording fits a desktop app as well as a command-line tool.
- What a private repository costs and lacks is in one place, "Change an answer" in
  `docs/maintaining.md`.

## v0.3.0

### Action required in projects

- **In a private repository, change the visibility answer to private.** Copier now asks whether
  the repository is public or private. The default, public, keeps an existing project as it was.
  A binary's or service's release in a private repository stopped at the attestation step,
  because GitHub attests only in public repositories unless the account has Enterprise Cloud.
  Before the next release, merge the change that
  `uvx copier update --defaults --vcs-ref=:current: --data visibility=private` makes. A published
  library can't be private, because a private library can't publish to crates.io. Copier refuses
  the answer until you also pass `--data publish_crate=false`.

### Changed

- The archives a binary's release workflow passes from its build jobs to its publish job expire
  after 7 days.
- A private project's releases skip attestation, and a service's image isn't signed, because a
  keyless cosign signature would name the private repository in Sigstore's public log. Binaries
  still ship `SHA256SUMS`, and the image still gets its version, minor and `latest` tags.
- A private project's `CONTRIBUTING.md` drops the setup steps only a public repository needs. It
  says that protecting `main` needs GitHub Pro, and that macOS and Windows minutes cost more.
- In a private project, security reports go in issues, and the issue templates no longer link to
  private advisories.
- A private project's install docs explain how to sign in to `ghcr.io` with a classic
  `read:packages` token and how to fetch the repository with Git credentials.
- A private library can't publish to crates.io, and Copier says so.
- Except in a published library, `CONTRIBUTING.md` says how to switch between public and private.
  That includes deleting a service's public `ghcr.io` package before it goes private, because
  GitHub can't make a public package private again.

## v0.2.0

### Action required in projects

- **Fix what the new `docs_layout` rule and the stricter `docs_index` rule report.**
  `just policy` checks a 12th rule, `docs_layout`. The files in `docs_files` must exist.
  `README.md` must have one `#` title and exactly the `##` sections in `readme_sections`, in
  order. Its Documentation section must hold only `- [Title](path): description.` entries, each
  description ending in `.`. Every page in `docs/` must open with a title, a blank line and a
  paragraph, and no HTML may be left open. `docs_index` now counts only links in the README's
  Documentation section, so a page linked only from elsewhere in the README fails, and a page in a
  subdirectory of `docs/` must be linked from a page in the directory above it. The update adds
  both settings to `[workspace.metadata.policy]` in `Cargo.toml`. A README or docs page you edited
  may fail until it has that shape.

### Changed

- `AGENTS.md` has a Docs section and `docs/style.md` a Documentation section. They cover a short
  README with fixed sections, one page per reader task linked from the index, the page shape and
  voice, where design decisions and compatibility promises go, and updating a page in the same
  pull request as the change.

## v0.1.0

The first release. It generates a binary, service or library workspace with trellis's custom
lints, `trellis-policy` and its 11 structure rules, CI and release workflows, and the docs and
agent rules a project starts with.
