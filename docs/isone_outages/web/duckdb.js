const ready = (async () => {
  const duckdb = await import(
    'https://cdn.jsdelivr.net/npm/@duckdb/duckdb-wasm@1.33.1-dev57.0/+esm'
  );
  const bundles = duckdb.getJsDelivrBundles();
  const bundle = await duckdb.selectBundle(bundles);
  const workerUrl = URL.createObjectURL(
    new Blob([`importScripts("${bundle.mainWorker}");`], {
      type: 'text/javascript',
    }),
  );
  const worker = new Worker(workerUrl);
  const database = new duckdb.AsyncDuckDB(
    new duckdb.ConsoleLogger(duckdb.LogLevel.WARNING),
    worker,
  );

  try {
    await database.instantiate(bundle.mainModule, bundle.pthreadWorker);

    const response = await fetch('data/outages.duckdb');
    if (!response.ok) {
      throw new Error(`Unable to load outages.duckdb (${response.status})`);
    }
    const fileName = 'outages.duckdb';
    await database.registerFileBuffer(
      fileName,
      new Uint8Array(await response.arrayBuffer()),
    );
    await database.open({
      path: fileName,
      accessMode: duckdb.DuckDBAccessMode.READ_ONLY,
      query: {
        castBigIntToDouble: false,
        castTimestampToDate: true,
      },
    });
    return database.connect();
  } finally {
    URL.revokeObjectURL(workerUrl);
  }
})();

window.duckdbQuery = async function duckdbQuery(sql) {
  const connection = await ready;
  const table = await connection.query(sql);
  return JSON.stringify(
    table.toArray().map((row) => row.toJSON()),
    (_key, value) => (typeof value === 'bigint' ? value.toString() : value),
  );
};
