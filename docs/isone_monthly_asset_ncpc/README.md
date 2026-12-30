

The NCPC database is served from `web/data/monthly_asset_ncpc.parquet`. The small
JavaScript bridge initializes the WebAssembly worker, opens the database
read-only, and exposes one query function. Dart builds and runs the filter
queries, handles the form, and renders the table. Bulma provides the page
styling.

The browser downloads DuckDB-Wasm and Bulma from jsDelivr. The app itself and
the database are served locally.

## Running and building

To run the app, activate and use [`package:webdev`](https://dart.dev/tools/webdev):
```bash
dart pub global activate webdev
cd docs/isone_monthly_asset_ncpc
webdev serve web:9321
```

When you are done editing, to publish the report, do:
```bash
webdev build

src="build"
dest="/home/adrian/Software/Apps/public/docs/projects/isone_monthly_asset_ncpc"

mkdir -p "$dest/data"
cp "$src/index.html" "$src/main.dart.js" "$src/styles.css" "$src/duckdb.js" "$dest/"
cp "$src/data/monthly_asset_ncpc.parquet" "$dest/data/"
```

