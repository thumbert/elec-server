

A Dart web example that loads a DuckDB database in the browser with
[DuckDB-Wasm](https://duckdb.org/docs/stable/clients/wasm/overview.html).

The NCPC database is served from
`web/data/monthly_asset_ncpc.parquet`. The small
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
```

When you are done editing, to publish the report, do:

```bash
rm -r "/home/adrian/Software/Apps/public/docs/projects/basket_option"
cp -r "/home/adrian/Documents/repos/git/thumbert/rascal/html/docs/projects/basket_option/web" /home/adrian/Software/Apps/public/docs/projects/basket_option
```

If you don't have `webdev` installed, do `dart install webdev` first. 

```bash
cd docs/isone_monthly_asset_ncpc
webdev serve web:9321
```

