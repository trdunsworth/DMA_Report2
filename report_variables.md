# Variables Created in `report.qmd`

This document catalogs every variable assigned at the top level across all executable R code chunks in `report.qmd`. Variables defined only inside function bodies (e.g., `df`, `data_file`, `base_path` inside `load_week_data()` / `load_phone_data()`) are local to those functions and are not listed here.

---

## Chunk: `setup` (lines 165–230)

No variables created. This chunk only loads packages via `library()`.

---

## Chunk: `dataframes` (lines 232–664)

### User Configuration

| Variable | Type | Value / Purpose |
|---|---|---|
| `USE_MANUAL_WEEK` | logical | `TRUE` — use manually specified week |
| `MANUAL_WEEK_NUM` | numeric | `28` — week number to analyze |
| `MANUAL_WEEK_YEAR` | numeric | `2026` — year of the week |

### Week Calculation — Manual Branch (`USE_MANUAL_WEEK == TRUE`)

| Variable | Type | Purpose |
|---|---|---|
| `current_week_num` | numeric | Current week number (from `MANUAL_WEEK_NUM`) |
| `current_year` | numeric | Current year (from `MANUAL_WEEK_YEAR`) |
| `jan1` | Date | January 1 of the analysis year |
| `jan1_dow` | numeric | Day of week of Jan 1 |
| `days_to_first_sunday` | numeric | Days to first Sunday |
| `first_sunday` | Date | First Sunday of ISO week 1 |
| `current_week_start` | Date | Start date of current/reporting week |
| `current_week_end` | Date | End date of current/reporting week |
| `last_week_num` | numeric | Comparison week number |
| `last_year` | numeric | Comparison week year |
| `dec31_prev` | Date | Dec 31 of previous year (week-1 wrap branch only) |
| `last_week_start` | Date | Start date of comparison week |
| `last_week_end` | Date | End date of comparison week |
| `REPORT_DATE` | Date | Day after current week ends |
| `report_week_start` | Date | Start of report week |
| `report_week_num` | numeric | ISO week number of report week |
| `report_year` | numeric | ISO year of report week |

### Week Calculation — Automatic Branch (`USE_MANUAL_WEEK == FALSE`)

| Variable | Type | Purpose |
|---|---|---|
| `REPORT_DATE` | Date | `Sys.Date()` |
| `report_week_start` | Date | Sunday start of report week |
| `report_week_num` | numeric | ISO week of report week |
| `report_year` | numeric | Year of report week |
| `current_week_start` | Date | Start of reporting week (1 week prior) |
| `current_week_end` | Date | End of reporting week |
| `current_week_num` | numeric | ISO week of reporting week |
| `current_year` | numeric | ISO year of reporting week |
| `last_week_start` | Date | Start of comparison week |
| `last_week_end` | Date | End of comparison week |
| `last_week_num` | numeric | ISO week of comparison week |
| `last_year` | numeric | ISO year of comparison week |

### Shared Week Variables (after if/else)

| Variable | Type | Purpose |
|---|---|---|
| `WEEK_NUMBER` | numeric | Current week number |
| `WEEK_START_DATE` | Date | Current week start |
| `WEEK_END_DATE` | Date | Current week end |
| `LAST_WEEK_NUMBER` | numeric | Last week number |
| `LAST_WEEK_START_DATE` | Date | Last week start |
| `LAST_WEEK_END_DATE` | Date | Last week end |
| `WEEK_START_FORMATTED` | character | `"dd Mon"` formatted start |
| `WEEK_END_FORMATTED` | character | `"dd Mon"` formatted end |
| `LAST_WEEK_START_FORMATTED` | character | `"dd Mon"` formatted last start |
| `LAST_WEEK_END_FORMATTED` | character | `"dd Mon"` formatted last end |

### Helper Functions

| Variable | Type | Purpose |
|---|---|---|
| `load_week_data` | function | Loads CAD incidents CSV for a given week/year |
| `load_phone_data` | function | Loads phone hourly CSV for a given week/year |

### Data Loading

| Variable | Type | Purpose |
|---|---|---|
| `current_week_event` | data.frame / tibble | Current week CAD data |
| `last_week_event` | data.frame / tibble | Last week CAD data |
| `current_week_phone` | data.frame / tibble or `NULL` | Current week phone data |
| `last_week_phone` | data.frame / tibble or `NULL` | Last week phone data |

### Last 4 Weeks

| Variable | Type | Purpose |
|---|---|---|
| `last_4_weeks_event` | list | List of CAD data frames (4 weeks) |
| `last_4_weeks_phone` | list | List of phone data frames (4 weeks) |
| `week_offset_start` | Date | Loop variable — start of each offset week |
| `week_offset_num` | numeric | Loop variable — week number |
| `week_offset_year` | numeric | Loop variable — year |
| `phone_data` | data.frame / tibble or `NULL` | Loop variable — loaded phone data |
| `last_4_weeks_event_combined` | data.frame / tibble or `NULL` | Combined CAD data for last 4 weeks |
| `last_4_weeks_phone_combined` | data.frame / tibble or `NULL` | Combined phone data for last 4 weeks |
| `DYNAMIC_TITLE` | character | Dynamically generated report title |

---

## Chunk: `display-week-info` (lines 666–681)

No new variables created (only prints existing week variables).

---

## Chunk: `global-options` (lines 683–760)

### Palettes

| Variable | Type | Purpose |
|---|---|---|
| `palette_cyan_base` | character vector | Base cyan color palette |
| `palette_blue_base` | character vector | Base blue color palette |
| `palette_red_base` | character vector | Base red color palette |
| `palette_cyan_24` | character vector | 24-color cyan ramp |
| `palette_blue_24` | character vector | 24-color blue ramp |
| `palette_red_24` | character vector | 24-color red ramp |

### Helper Functions

| Variable | Type | Purpose |
|---|---|---|
| `q90` | function | Safe 90th percentile with `na.rm = TRUE` |
| `q99` | function | Safe 99th percentile with `na.rm = TRUE` |
| `iqr_safe` | function | Safe IQR with `na.rm = TRUE` |

---

## Chunk: `flexible-defaults` (lines 762–807)

No top-level variables created. Defines the `to_ft()` helper function (with locals `df`, `ft`, `num_cols`).

---

## Chunk: `data-processing` (lines 813–908)

| Variable | Type | Purpose |
|---|---|---|
| `df_event` | data.frame / tibble | Current week event data (primary) |
| `df_phone` | data.frame / tibble or `NULL` | Current week phone data |
| `df_l_event` | data.frame / tibble | Last week event data |
| `df_l_phone` | data.frame / tibble or `NULL` | Last week phone data |
| `numeric_cols` | character vector | Names of numeric columns to convert |
| `existing_numeric_cols` | character vector | Numeric columns that actually exist in the data |

> This chunk also adds/overwrites columns `week_no`, `hour`, `dow`, `priority`, and `processing_seconds` on `df_event` and `df_l_event`, but these are data frame columns, not standalone variables.

---

## Chunk: `kpi-calculations` (lines 914–1142)

### LAW Priority 1 SLA (<= 60s)

| Variable | Type | Purpose |
|---|---|---|
| `law_p1_current` | filtered data.frame | Current week LAW P1 records |
| `law_p1_compliant_current` | filtered data.frame | Current week LAW P1 compliant (<= 60s) |
| `law_p1_sla_current` | numeric | Current week LAW P1 SLA % |
| `law_p1_last` | filtered data.frame | Last week LAW P1 records |
| `law_p1_compliant_last` | filtered data.frame | Last week LAW P1 compliant |
| `law_p1_sla_last` | numeric | Last week LAW P1 SLA % |

### LAW Priority 2 SLA (<= 120s)

| Variable | Type | Purpose |
|---|---|---|
| `law_p2_current` | filtered data.frame | Current week LAW P2 records |
| `law_p2_compliant_current` | filtered data.frame | Current week LAW P2 compliant |
| `law_p2_sla_current` | numeric | Current week LAW P2 SLA % |
| `law_p2_last` | filtered data.frame | Last week LAW P2 records |
| `law_p2_compliant_last` | filtered data.frame | Last week LAW P2 compliant |
| `law_p2_sla_last` | numeric | Last week LAW P2 SLA % |

### FIRE/EMS SLA (<= 64s and <= 106s)

| Variable | Type | Purpose |
|---|---|---|
| `fire_ems_current` | filtered data.frame | Current week FIRE/EMS records |
| `fire_ems_64_compliant_current` | filtered data.frame | Current week <= 64s compliant |
| `fire_ems_106_compliant_current` | filtered data.frame | Current week <= 106s compliant |
| `fire_ems_64_sla_current` | numeric | Current week FIRE/EMS <= 64s SLA % |
| `fire_ems_106_sla_current` | numeric | Current week FIRE/EMS <= 106s SLA % |
| `fire_ems_last` | filtered data.frame | Last week FIRE/EMS records |
| `fire_ems_64_compliant_last` | filtered data.frame | Last week <= 64s compliant |
| `fire_ems_106_compliant_last` | filtered data.frame | Last week <= 106s compliant |
| `fire_ems_64_sla_last` | numeric | Last week FIRE/EMS <= 64s SLA % |
| `fire_ems_106_sla_last` | numeric | Last week FIRE/EMS <= 106s SLA % |

### Overall Metrics (current vs. last week)

| Variable | Type | Purpose |
|---|---|---|
| `total_calls_current` | numeric | Current week call count |
| `total_calls_last` | numeric | Last week call count |
| `mean_pds_current` | numeric | Mean `phone_duration_seconds` (current) |
| `mean_pds_last` | numeric | Mean `phone_duration_seconds` (last) |
| `median_pds_current` | numeric | Median `phone_duration_seconds` (current) |
| `median_pds_last` | numeric | Median `phone_duration_seconds` (last) |
| `mean_pcos_current` | numeric | Mean `pre_cad_offset_seconds` (current) |
| `mean_pcos_last` | numeric | Mean `pre_cad_offset_seconds` (last) |
| `median_pcos_current` | numeric | Median `pre_cad_offset_seconds` (current) |
| `median_pcos_last` | numeric | Median `pre_cad_offset_seconds` (last) |
| `mean_is_current` | numeric | Mean `interview_seconds` (current) |
| `mean_is_last` | numeric | Mean `interview_seconds` (last) |
| `median_is_current` | numeric | Median `interview_seconds` (current) |
| `median_is_last` | numeric | Median `interview_seconds` (last) |
| `mean_dqs_current` | numeric | Mean `dispatch_queue_seconds` (current) |
| `mean_dqs_last` | numeric | Mean `dispatch_queue_seconds` (last) |
| `median_dqs_current` | numeric | Median `dispatch_queue_seconds` (current) |
| `median_dqs_last` | numeric | Median `dispatch_queue_seconds` (last) |
| `mean_ps_current` | numeric | Mean `processing_seconds` (current) |
| `mean_ps_last` | numeric | Mean `processing_seconds` (last) |
| `median_ps_current` | numeric | Median `processing_seconds` (current) |
| `median_ps_last` | numeric | Median `processing_seconds` (last) |

> Note: `mean_pds_current`, `mean_pds_last`, `median_pds_current`, and `median_pds_last` are first assigned from `pickup_delay_seconds` and then **overwritten** with values from `phone_duration_seconds`. Their final values reflect phone duration.

### Week-over-Week Changes

| Variable | Type | Purpose |
|---|---|---|
| `event_volume_change` | numeric | Difference in total call volume |
| `event_volume_pct` | numeric | Percent change in call volume |
| `is_mean_change` | numeric | Change in mean interview seconds |
| `is_mean_pct` | numeric | Percent change in mean interview seconds |
| `is_med_change` | numeric | Change in median interview seconds |
| `is_med_pct` | numeric | Percent change in median interview seconds |
| `dqs_mean_change` | numeric | Change in mean dispatch queue seconds |
| `dqs_mean_pct` | numeric | Percent change in mean dispatch queue seconds |
| `dqs_med_change` | numeric | Change in median dispatch queue seconds |
| `dqs_med_pct` | numeric | Percent change in median dispatch queue seconds |
| `phone_mean_change` | numeric | Change in mean phone duration seconds |
| `phone_mean_pct` | numeric | Percent change in mean phone duration |
| `phone_med_change` | numeric | Change in median phone duration seconds |
| `phone_med_pct` | numeric | Percent change in median phone duration |
| `proc_mean_change` | numeric | Change in mean processing seconds |
| `proc_mean_pct` | numeric | Percent change in mean processing |
| `proc_med_change` | numeric | Change in median processing seconds |
| `proc_med_pct` | numeric | Percent change in median processing |

### Functions

| Variable | Type | Purpose |
|---|---|---|
| `trend_indicator` | function | Returns ✓ / ⚠ / ✗ / — based on thresholds |
| `compute_phone_week_metrics` | function | Computes 9-1-1 answer-time metrics for a phone data frame |

### SLA Status Indicators

| Variable | Type | Purpose |
|---|---|---|
| `law_p1_status` | character | Status icon for LAW P1 SLA |
| `law_p2_status` | character | Status icon for LAW P2 SLA |
| `fire_ems_64_status` | character | Status icon for FIRE/EMS <= 64s |
| `fire_ems_106_status` | character | Status icon for FIRE/EMS <= 106s |

### Phone Metrics (9-1-1 Answer Standards)

| Variable | Type | Purpose |
|---|---|---|
| `phone_current_metrics` | tibble or `NULL` | Current week phone metrics |
| `phone_last_metrics` | tibble or `NULL` | Last week phone metrics |
| `phone_rolling_prior4` | numeric | Rolling 4-week pct answered <= 15s |
| `phone_rolling_prior4_20` | numeric | Rolling 4-week pct answered <= 20s |
| `phone_status_15` | character | Status icon for 15s standard |
| `phone_status_20` | character | Status icon for 20s standard |

---

## Chunk: `kpi-summary-table` (lines 1146–1266)

| Variable | Type | Purpose |
|---|---|---|
| `kpi_summary` | tibble | Weekly KPI summary table |
| `PHONE_PCT_15_CURRENT` | numeric | Current week pct answered <= 15s |
| `PHONE_PCT_20_CURRENT` | numeric | Current week pct answered <= 20s |
| `PHONE_PCT_15_LAST` | numeric | Last week pct answered <= 15s |
| `PHONE_PCT_20_LAST` | numeric | Last week pct answered <= 20s |
| `PHONE_PCT_15_ROLLING` | numeric | Rolling 4-week pct <= 15s |
| `PHONE_PCT_20_ROLLING` | numeric | Rolling 4-week pct <= 20s |

---

## Chunk: `executive-insights` (lines 1272–1343)

| Variable | Type | Purpose |
|---|---|---|
| `insights` | list | List of insight strings |
| `direction` | character | `"increased"` / `"decreased"` (set inside if-blocks) |
| `sla_issues` | character vector | Accumulated SLA issue messages |
| `status15` | character | `"met"` / `"near"` / `"below"` for 15s |
| `status20` | character | `"met"` / `"near"` / `"below"` for 20s |
| `delta15` | numeric | Week-over-week change in 15s pct |
| `delta20` | numeric | Week-over-week change in 20s pct |
| `dir15` | character | `"improved"` / `"declined"` / `"held steady"` (15s) |
| `dir20` | character | `"improved"` / `"declined"` / `"held steady"` (20s) |
| `diff_roll15` | numeric | Difference from rolling baseline (15s) |
| `diff_roll20` | numeric | Difference from rolling baseline (20s) |

---

## Chunk: `missing-values-plot` (lines 1349–1398)

| Variable | Type | Purpose |
|---|---|---|
| `missing_event_cols_count` | numeric | Count of event columns with missing values |
| `missing_phone_cols_count` | numeric | Count of phone columns with missing values |
| `missing_event_counts` | named integer vector | Missing counts per event column |
| `missing_phone_counts` | named integer vector | Missing counts per phone column |
| `missing_event_summary` | tibble | Event columns with `missing_count > 0` |
| `missing_phone_summary` | tibble | Phone columns with `missing_count > 0` |
| `max_miss_event_col` | character | Event column with most missing values |
| `max_miss_phone_col` | character | Phone column with most missing values |
| `event_start_missing_count` | numeric | Calls missing `incident_start_time` |
| `event_start_missing_pct` | numeric | Percent of calls missing `incident_start_time` |
| `missing_event_plot` | ggplot object | Missing values plot |

---

## ⚠️ Variables Referenced but Never Defined

The following variables are **used** in `report.qmd` but are never assigned within the visible portion of the file (the file ends at line 1407 at `### Phone Summary`). They may be intended for the truncated remainder of the document, or they represent bugs:

| Variable | Where referenced | Defined instead |
|---|---|---|
| `call_volume_change` | `executive-insights` | `event_volume_change` is defined |
| `call_volume_pct` | `executive-insights` | `event_volume_pct` is defined |
| `median_phone_current` | `executive-insights` | Not defined anywhere |
| `phone_pct` | `executive-insights` | Not defined anywhere |

---

## Summary Count

- **Top-level variables created:** ~135 across 7 executable chunks
- **Functions defined:** 8 (`load_week_data`, `load_phone_data`, `q90`, `q99`, `iqr_safe`, `trend_indicator`, `compute_phone_week_metrics`, `to_ft`)
- **Undefined-but-referenced:** 4 variables flagged above
