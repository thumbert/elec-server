A Dart web example that loads a DuckDB database in the browser with
[DuckDB-Wasm](https://duckdb.org/docs/stable/clients/wasm/overview.html).

The outage database is served from `web/data/outages.duckdb`. The small
JavaScript bridge initializes the WebAssembly worker, opens the database
read-only, and exposes one query function. Dart builds and runs the filter
queries, handles the form, and renders the table. Bulma provides the page
styling.

The browser downloads DuckDB-Wasm and Bulma from jsDelivr. The app itself and
the database are served locally.

## Running and building

To run the app,
activate and use [`package:webdev`](https://dart.dev/tools/webdev):

```
dart pub global activate webdev
webdev serve
```

Then open the URL printed by `webdev`. A regular static file server can serve
the production build, but it must preserve the `web/data` directory and allow
the DuckDB-Wasm worker and database request.

To build a production version ready for deployment,
use the `webdev build` command:

```
webdev build
```

To learn how to interop with web APIs and other JS libraries,
check out https://dart.dev/interop/js-interop.
