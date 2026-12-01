# Autumn extensions

First-party extensions for [Autumn](https://github.com/buildxlabs/autumn), served over HTTPS so Autumn can install and update them without bundling any scrapers in the app. Autumn ships with no preset repositories: you add this one yourself.

## Add this repository

In Autumn, go to **Extensions → Repositories → Add** and enter this exact URL:

```
https://raw.githubusercontent.com/buildxlabs/autumn-extensions/main/index.json
```

Autumn expects the URL of `index.json` itself, not a base URL. The files are served from `raw.githubusercontent.com` on `main`.

## Extensions

| ID | Name | Version | Type | Files |
| --- | --- | --- | --- | --- |
| `subsplease` | SubsPlease | 1.0.0 | torrent-provider | [manifest.json](extensions/subsplease/manifest.json), [main.luau](extensions/subsplease/main.luau) |

SubsPlease searches `https://subsplease.org/api/?f=search&tz=UTC&s=<query>` and declares the `subsplease.org` host.

## Layout

```
index.json                              repository index (schema_version 1)
extensions/<id>/manifest.json           one manifest per extension
extensions/<id>/main.luau               the Luau payload referenced by payload_url
scripts/check.sh                        verifies every payload digest
```

## Publishing an update

1. Edit `extensions/<id>/main.luau` and bump `version` in **both** `extensions/<id>/manifest.json` and the matching entry in `index.json`.
2. Recompute the payload digest:

   ```sh
   shasum -a 256 extensions/<id>/main.luau   # macOS
   sha256sum extensions/<id>/main.luau       # Linux
   ```

   Paste the 64 hex characters into `sha256` in **both** the manifest and the index entry. The digest covers the raw payload file bytes, not the manifest.
3. Run `sh scripts/check.sh`, then commit and push to `main`.

`scripts/check.sh` recomputes every digest from the `payload_url` in each manifest and fails if one no longer matches, so an edited payload cannot ship with a stale digest.

## Author guide

The full extension author guide is coming in the Autumn repository: [buildxlabs/autumn#327](https://github.com/buildxlabs/autumn/issues/327).

## License

MIT. Copyright (c) 2026 buildxlabs. See [LICENSE](LICENSE).
