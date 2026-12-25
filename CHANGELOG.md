# Changelog

## TODO:
- Clean up all the lints, warnings
- Zip the json files for lower disk usage.  For daily archives, keep one 
  zip file for a year worth of data.  
- Move ISONE Monthly Asset NCPC to DuckDB
- test

# 2026-12-26
- Finished docs/isone_outages!  
- Added docs/isone_monthly_asset_ncpc

# 2026-12-24
- Have docs/isone_outages working. 

# 2026-12-19
- Start adding ISONE short term outages 

# 2026-12-18
- Start supporting an accessToken on all client calls

# 2026-12-06
- Add PJM pnode_table client to DuckDB.  Deprecate the Mongo PtidApi. 

# 2026-11-25
- Add USGS water data API example

# 2026-11-21
- Add NYISO load actuals, load forecast sql files.

# 2026-11-15
- Clean up some of the test failures.  There are more to go!
- Make an example of using Dart for Web at /docs/demo_web_ui that uses Bulma for styling

# 2026-11-01
- Fix download_rate_board_offers.dart for MA.  Parsing of # months in term failed
  because of new input.

# 2026-10-06
- Small modifications to lib_mis_reports.dart on how to extract the report date 
  and the account number.  Change the assumptions on the file name, e.g. start 
  counting underscores from the beginning rather than the end!
- Fix parsing of MA retail offers.  They started to add a ¢ at the end of the 
  number (for cuteness.)  The CT offers are now broken, they moved to a 
  Cloudflare solution that currently does not display anything!  Yay.  

# 2026-09-16
- Experiment with sd_dacleared in DuckDB

# 2026-09-15
- Experiment with sr_dalocsum and sr_rtlocsum in DuckDB

# 2026-09-09
- Started work on docs/basket_option hedging

# 2026-08-27
- Some experiments with the hq_hydro_data.sql file.

# 2026-08-24
- Small fix to the SR_RTCUSTSUM ingestion

# 2026-08-21
- Change SR_RTCUSTSUM ingestion to not convert "" values to 0.0 in tab1. 
- Small change in logging for update_isone_morning_report

# 2026-08-17
- Modify MIS report reading to allow for empty lines at the end of the CSV file
- Fix several lints

# 2026-08-14
- Finish download_isone_ptid_table.dart job, send email, etc. 

# 2026-08-13
- Revamp ISONE ptid table process.  Write to DuckDB.  Keep track of when 
  nodes are added/terminated.  Set up daily job.

# 2026-07-18
- Add ISONE DA binding constraints api based on DuckDB

# 2026-07-17
- Fix long-term standing issue with running puppeteer from a non-interacting shell.
  See lib/src/db/utilities/retail_suppliers_offers_archive.dart

# 2026-07-15
- Add an example of processing an xml file with DuckDB.  
  sql/isone/net_tie_schedules.sql.  I'm ducked! 

# 2026-07-08
- Add nyiso capacity prices for monthly auctions.  Download from iso. 
- Add nyiso capacity season 

# 2026-07-03
- Some sql work for hq_fuel_mix.sql

# 2026-07-02
- Add client functions for ISONE MRA results and bids/offers.

# 2026-06-24
- Add HQ fuel mix client

# 2026-06-17
- Migrate nyiso ptid table to Rust/DuckDB

# 2026-06-08
- Add lib/client/nyiso/binding_constraints.dart

# 2026-06-07
- Fix read_json issue in DuckDB 1.5.3 regarding default timestamptz fields. 
  See sql/actual_interchange.sql for an example.

# 2026-06-06
- Fix NyisoPtidTableArchive.  The file format changed. 

# 2026-05-27
- An EPA hourly emissions client
- Work on EPA emissions data: hourly, daily, mats  

# 2026-05-06
- Fix the masked da_demand_bid.dart column to be maskedLocationId not maskedAssetId

# Release 2026-05-01
- Add Nodal contracts client

# Release 2026-04-27
- Start ice_settlements.sql

# Release 2026-04-15
- Add ui/eod_settlements client

# Release 2026-03-18
- Fix urls in the extension methods for LMPs

# Release 2026-03-17
- Add extension methods to calculate daily and monthly LMPs to several ISOs.  

# Release 2026-02-27
- Fix Energy Offers client.  Run the tests dude!

# Release 2026-02-22
- Bump timezone to 0.11.0

# Release 2026-02-18
- Add a NYISO zonal uplift client and sql file

# Release 2026-02-16 
- Fix CT suppliers backlog for 2025-12 Eversource.  The spreadsheet format changed (again)

# Release 2026-02-09
- Got rid of old LMP apis.  Focusing on DuckDB for now.   

# Release 2026-02-04
- Created isone/events_calendar.sql

# Release 2026-01-18
- Some work on ARA masked bids

# Release 2026-01-05
- Moved code to reduct

# Release 2025-12-26
- Various improvements to reduct. 
- Made SQL file to ingest Census population data

# Release 2025-12-21
- Made SQL file for ingesting EIA storage data

# Release 2025-12-02
- Fix multiple lints, 63 remaining problems...

# Release 2025-11-30
- Remove dependency of package tuple. 
- Fix multiple lints, 346 remaining problems...

# Release 2025-11-28
- Hide all implementation details for the DuckDB code generator.  

# Release 2025-11-21
- Expose lib_duckdb_builder

# Release 2025-11-16
- Fix ISONE ptid node table definition with NECEC addition

# Release 2025-11-09
- Change lib/client/lmp.dart to work with LmpComponent shortNames

# Release 2025-11-05
- Use Dart archive package for gzipping to avoid system dependencies.

# Release 2025-11-03
- Fix minor things on isone morning report.
- Gzip MRA bids/offer files too

# Release 2025-11-01
- Add client/lmp.dart to get LMP prices from DuckDB (the new stack)
- Support all unsigned number variants for DuckDB numeric types in lib_duckdb_builder.

# Release 2025-10-27
- Add lib/src/utils/lib_duckdb_builder.dart to help autogenerate Rust code for an Archive, etc. 
  Used it for the first time for the ISONE participant lists.  Will make a Dart version of this 
  too.

# Release 2025-10-22
- Add pyproject.toml
- Bump up to lints 6.0.  Applied a few dart fix rules.  Still 468 "problems".
- Switch from special DaCongestion compact MongoDB + rle to simply DuckDB.   

# Release 2025-10-13
- Add warning to migrate to plotly 3.x

# Release 2025-09-29
- Set up job for morning report.  Add NECEC. 

# Release 2025-09-07
- Add report on Canadian generation

# Release 2025-08-27
- Fix ct_supplier_backlog_rates to support UI hardship customer counts.  Remove dependency on 
  puppeteer as it was not really needed and was giving errors. 

# Release 2025-08-16
- Add extension method toHtml() to List<List<String>>

# Release 2025-08-03
- exclude 2025-07-24 from IESO 24h check.  They messed up again. 
  Do populate the missing hour with the average of the values for the hour previous and after.

# Release 2025-07-11
- Fix CT backlog ingestion.  They broke the file format again!

# Release 2025-06-23
- Add better help and examples to qplot. 

# Release 2025-06-21
- Fix Plotly traces in dacongestion.dart.

# Release 2025-06-18
- Revert Plotly.exportJs() to not use await, because it's not allowed.  

# Release 2025-06-15
- First release of qplot.  Let's see if this is as useful as I hope it will be.
- Modify Plotly.now() to launch the default browser if file path is not specified.
  Added an await in front of the js Plotly.newPlot() invocation.

# Release 2025-05-27
- Some work on HQ water data

# Release 2025-05-14
- Fix IESO data break on 5/1/2025.  They won't fix it.

# Release 2025-04-16
- Fix CT suppliers backlog, had some issues with division by zero

# Release 2025-04-06
- Change NYISO TCC clearing price archive constructor

## Release 2025-03-30
- Convert ISONE energy offers to json format and support DuckDB only

## Release 2025-03-28
- Fix MRA results file format break

## Release 2025-03-26
- Don't delete all documents from Mongo collections on archive.setup() method!  Bad design! 

## Release 2025-03-09
- Fix MRA results file format break

## Release 2025-02-28
- Deal with empty DA binding constraints file, failed on 2/27/2025 
- Don't export mailtrap in utils library

## Release 2025-02-20
- Some work on mailtrap

## Release 2025-02-12
- Make a simple mailtrap email client
- Fix masked isone rt energy offers yet again

## Release 2025-02-10
- Fix masked demand bids DuckDB enum

## Release 2025-02-08
- Add firstMonth/lastMonth to the MisReportArchive class to skip ingestion once 
  the reports have been retired.

## Release 2025-01-07
- Fix ISONE Monthly Asset NCPC files with no data for the entire month.  

## Release 2025-01-06
- Change IESO public urls

## Release 2024-12-18
- Stop pulling utility rates for Springfield, MA -- they are no longer published

## Release 2024-12-02
- Add a timeout to downloadUrl from lib_iso_express

## Release 2024-11-30
- Fix issue with Supplier backlog rates

## Release 2024-11-28
- Make sql/nrc_generation_status.sql to create DuckDB 

## Release 2024-11-26
- ISONE Wholesale Load Cost report publishes RTLO data that is sometimes a string. 

## Release 2024-10-28
- Escape checks for 2024-10-18 for IESO RT demand data.  It's incomplete. 

## Release 2024-10-23
- Download ISONE sevenday solar forecast with puppeteer or python. 

## Release 2024-09-22
- Add ISONE RT prices to a duckdb database.

## Release 2024-08-26
- Create a getStack() function for the energy offers using the DuckDb infra.  

## Release 2024-08-19
- Rename NyisoDaEnergyOfferArchive to NyisoEnergyOfferArchive as it contains both 
  the DAM and the HAM markets!

## Release 2024-08-14
- Create folder notes/sql/ to keep examples of queries, etc.  In particular, made 
  an example on how to extract MIS versions from a table in notes/sql/mis_version.sql
- Add functionality to lib/client/da_energy_offer.dart to use DuckDB output.  

## Release 2024-08-03
- Cleanup ISONE DA/RT energy offers DuckDB process

## Release 2024-08-02
- Update dependencies

## Release 2024-07-29
- Work on ISONE MRA capacity bid offers and results archive.  Put them 
  both in the same db. 
- Work on ISONE rt reserve price archive

## Release 2024-07-26
- More work on nyiso energy offers

## Release 2024-07-22
- More work on nyiso energy offers SQL queries

## Release 2024-07-16
- Added ISONE rt_reserve_prices archive.  Not done yet
- Worked on nyiso stack.  Create a query that constructs the stack.  

## Release 2024-07-10
- Export ISONE morning report, 7 day capacity report dbs
- Upload NYISO energy offers into DuckDb.  Experiment with some queries in lib/client/nyiso/energy_offers.sql

## Release 2024-07-04
- Small improvements to the ISONE DA and RT energy offers DuckDB 

## Release 2024-06-26
- Add ISONE MorningReport archive using DuckDb
- Add ISONE 7DayCapacity archive using DuckDb
- Add ISONE RT Energy Offers archive using DuckDb

## Release 2024-05-11
- Implement mra_capacity_bidoffer archive.  Started to experiment with DuckDb 

## Release 2024-03-11
- Add NormalTemperatureArchive, api, client
- Fix issue with ISONE DaCongestionCompactArchive because of gzipped storage introduced on 3/3.  
  Run your tests! 
- Export db_weather.dart  

## Release 2024-03-03
- In lib_mis_reports.dart, allow MIS reports to be gzipped. 
- Reworked ISONE hourly DA LMP archive to be gzipped and split by year 

## Release 2024-01-20
- Plotly.now names the html div with the filename to prevent conflicts if when 
  included into other html files.  

## Release 2024-01-09
- Fixed type bug in api_sd_rtload.

## Release 2024-01-06
- Add ISONE's RtSystemLoad5min data to Mongo.  Archive files are gzipped and split by year.  
  Looks cleaner.
- Add more demand data to the archive for ISONE and IESO  

## Release 2023-11-27
- Sort by month the API response from api/utilities/api_ct_supplier_backlog.dart

## Release 2023-11-24
- Add Isone historical behind the meter solar data to the DB, etc. 

## Release 2023-11-15
- Add a partition extension to an Iterable

## Release 2023-11-12
- Fix lints, bump dependencies up

## Release 2023-11-08
- Add ability to add eventHandlers for Plotly.exportJs 

## Release 2023-11-05
- Add historical CMP load data, expose API and Client

## Release 2023-10-15
- Got CT supplier backlog rates implemented (db, api, client).  Data from 2022-01.  
  Amazing how hard it is to publish correct data on the web (I'm looking at you, 
  energizect).

## Release 2023-10-12
- Fix corner case in DA energy offer priceQuantityOffers calculation.  Don't crash 
  if the unit is unavailable for the entire term. 

## Release 2023-10-02
- Correct the IESO tz location.  Add several more api points and methods to the client.

## Release 2023-10-01
- IESO work.  Archive the rt_zonal_demand and rt_generation.  
- Export db_ieso library

## Release 2023-09-28
- Add the Polygraph projects db and the CME settlement data to the bin/rebuild_mongo 
  script.
- Started work on CT supliers backlog archive. 

## Release 2023-09-27
- Change Plotly.now arguments, require a file.  Add Plotly.exportJs. 

## Release 2023-09-19
- .env variables capitalized.
- Add the Polygraph projects db and the CME settlement data to the bin/rebuild_mongo
  script.

## Release 2023-08-13
- Make API for polygraph projects.

## Release 2023-07-29
- Improved tests for cme data api and client.
- Moved the web documentation in web/apps/public folder for simple_web_server

## Release 2023-07-28
- Add cme data to the server api

## Release 2023-07-17
- Export files from the db folder

## Release 2023-07-10
- Archive the CME data every day.
- Minor lints

## Release 2023-07-03
- Fix minor bug in lib/api/api_masked_ids.dart.  Hardened up to not fail if some ids 
  don't exist.

## Release 2023-06-19
- Point FwdRes url for Summer23!
- Minor fixes to tests
- Fix CalculatorArchive dbConfig argument

## Release 2023-06-16
- Zip the daily cme text files

## Release 2023-06-12
- Recreate the mongo from scratch, bin/rebuild_mongo.dart
  
## Release 2023-06-05
- Fix change in ISONE masked Demand Bids json format.  Thanks ISO.

## Release 2023-05-31
- Bump lower version of sdk to 3.0.2
- Bump up packages

## Release 2023-05-29
- Make a CME settlements database.  Set up a job in bin/jobs/download_cme_files to archive 
  some settlement prices daily
- Bump the sdk upper limit to 4.0.0

## Release 2023-03-29
- Change signature of DaLmp client.  Take out the iso from the constructor

## Release 2023-02-24
- Be more lenient on Retail Offer types.  Don't panic if not one of the allowed offer types. 
Data is dirty and for informational purposes only.

## Release 2023-01-28
- Combine api_dalmp and api_rtlmp in one file, to abstract over the market.  Should 
  probably do the same thing for the client.
- 

## Release 2023-01-26
- Add rt_lmp_hourly for NYISO.  Get the api working and unify it with the one in ISONE.  
  Add tests. 
- Add api to get hourly prices for multiple ptids in columnar format
- Unify the api for price information to be 'isone/da', 'isone/rt' from 'dalmp', 'rtlmp'.  
  Will deprecate the existing routes in 2024-01-27
- Add a rtlmp client for this data similar to the existing dalmp client

## Release 2023-01-24
- Fix CT rates download.  I was downloading only the first page!  Duh.

## Release 2023-01-12
- Make sure dalmp prices are inserted in the db as doubles and not ints by some unhappy csv 
  reading.  It is requested by the dalmp client.  Added an explict conversion in the 
  `client/dalmp.dart`, `getHourlyLmp()` method.  Ideally, that shouldn't be needed.    
- 

## Release 2023-01-08
- Fix da_lmp_hourly to upload csv files if already downloaded.
- Make an example of using **actors** for uploading files in the db concurrently.  
  See `test/db//update_dbs_actors_test.dart` file.  A speedup of 5x was achieved when uploading 
  one month of DAM hourly price files for ISONE. 

## Release 2023-01-02
- Switch da_lmp_hourly in ISONE to the json webservices.  The public csv service is just not 
reliable enough.  Stop inserting the 'hourBeginning' field from the documents in the collection.  
It is not needed as all hours in the day are published so the info is redundant.  Save on storage 
too.  Modify da_congestion_compact to work with json files too
- Switch rt_lmp_hourly in ISONE to the json webservices


## Release 2022-12-14
- More work on retail offers.  Added MA residential offers.  Hope that the DB format has stabilized.

## Release 2022-12-09
- Add 'loadZone' to the retail suppliers offers API

## Release 2022-12-07
- Add a static method to RetailSuppliersOffers client to get the offers as of a given date

## Release 2022-12-05
- Create `retail_suppliers` db to store competitive suppliers offers.  
  Insert CT offers.  Create API and client.  

## Release 2022-11-17
- Add a method to get public auctionIds for ny tcc's 
- Update list of winter storms for NE

## Release 2022-10-31
- Extract names of most recent New England storms (not uploaded in the db)
- Fix ISONE zonal demand client, issues with the DST data

## Release 2022-10-23
- Add fuel mix for isone
- Track StJohns port activity
- Add archive for rt load nyiso and btm solar actuals
- Download TCC clearing prices programmatically using auctionId 

## Release 2022-10-03
- Fix api for isone zonal_demand, the documentation link, the server 
  binding

## 2.0.2 (released 2021-11-28)
- Improve forward_marks API and client.  Added a route to pull strip prices 
  in an efficient way (batch call to the DB and caching.)
- Switched to lints, applied dart fix

## 2.0.1 (released 2021-06-19)
- null-safety version stable

## 2.0.0 (released 2021-05-30)
- Move to null-safety

## 1.2.1 (released 2021-05-17)
- very little updates, again prepare for null safety migration

## 1.1.0 (released 2021-03-07)
- Draw a line in the sand and start preparing for null safety