# Adding a feature (with demo mode)

This guide set walks through adding a feature module to Super App, including its demo-mode support. It follows the
conventions in `AGENTS.md` and the `auth` package, the reference implementation. When in doubt, copy how `auth` does it.

## Quick path

1. Scaffold: `dart run melos run feature:add -- <name>` (answer the prompts, or pass flags). See [feature-cli.md](feature-cli.md).
2. Bootstrap and generate code: `dart run melos bootstrap` then `dart run melos run gen:all`
   (or `dart run melos run setup` on a fresh clone).
3. Replace the generated placeholders with the real logic: domain, data, presentation and the demo handlers.
4. Verify: `dart run melos run check`, then run the app with `DEMO_MODE=true`. See [testing-and-release.md](testing-and-release.md).

To remove a feature: `dart run melos run feature:remove -- <name>` (see [wiring-and-removal.md](wiring-and-removal.md)).

## Guides

| Guide | What it covers |
|---|---|
| [feature-cli.md](feature-cli.md) | `feature:add` and `feature:remove`: flags, prompts, menu and API options |
| [architecture-and-rules.md](architecture-and-rules.md) | How the pieces fit, the rules the review checks, the checklist |
| [feature-package.md](feature-package.md) | Layout of a feature package and what each layer does |
| [menu-entries.md](menu-entries.md) | The Home tile of a feature and its access policy |
| [api-services.md](api-services.md) | A feature with its own host, URLs per flavor and auth |
| [api-envelope-and-auth.md](api-envelope-and-auth.md) | Response envelope presets and auth schemes |
| [ui-kit.md](ui-kit.md) | `App*` components and the tecta or Material kit |
| [demo-mode.md](demo-mode.md) | Mock API, fixtures, scenarios and autofill |
| [wiring-and-removal.md](wiring-and-removal.md) | What the CLI wires into `main_app`, and how removal works |
| [testing-and-release.md](testing-and-release.md) | Tests, verification, commit and PR, cutting over to the real backend |
| [pitfalls.md](pitfalls.md) | Common mistakes and their fixes |
