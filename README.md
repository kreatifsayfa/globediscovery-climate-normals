# Globe Discovery travel climate dataset

Compare monthly climate averages and a 0–100 **weather score** for 368 travel destinations. The figures describe typical conditions, not a forecast for a particular trip. The dataset is from [Globe Discovery](https://globediscovery.com).

Version **2026.12.20** is a snapshot of the public API on 20 December 2026. It covers 178 countries and territories, with airport references for all destinations and offshore sea temperatures for 176. The source periods vary; the release date is not an observation date.

[Browse the analysis](notebooks/best-months.ipynb) · [View the 50-destination heatmap](notebooks/heatmap.png) · [Explore the interactive site](https://globediscovery.com/data)

- **`climate.csv`**: one row per destination per month (368 × 12 = 4,416 rows).
- **`destinations.json`**: one object per destination with all 12 months, best months, the climate source and extra fields (°F, humidity, share of hot days).
- **`seasonality.json`**: 89 distinct reporting areas mapped to 117 destinations.
- **`datapackage.json`**: [Frictionless Data](https://specs.frictionlessdata.io/data-package/) descriptor for all three files.
- **`notebooks/best-months.ipynb`**: a starter notebook. Recompute any comparisons from the current CSV rather than relying on saved output.

Licence: **CC BY-SA 4.0** (see [LICENSE](LICENSE)). Credit "Globe Discovery (globediscovery.com)" with a link. Share-alike is required because part of the station data is compiled from Wikipedia, which uses the same licence.

## Get the latest version

The bundled files are snapshots. To fetch replacements from the API (requires curl, Python 3 and network access), run the following, then review changes and update the package metadata and citations before distributing a new version:

```bash
./scripts/update.sh
```

Or read the live files directly:

| Format | URL |
|---|---|
| CSV, all destinations | https://globediscovery.com/api/v1/climate.csv |
| JSON, all destinations | https://globediscovery.com/api/v1/destinations.json |
| JSON, historical visitor demand | https://globediscovery.com/api/v1/seasonality.json |
| JSON, one destination | `https://globediscovery.com/api/v1/destinations/{slug}.json`, e.g. [lisbon.json](https://globediscovery.com/api/v1/destinations/lisbon.json) |
| Markdown, one destination | `https://globediscovery.com/destinations/{slug}.md` |

For MCP clients, see the [connection guide](https://globediscovery.com/agents). The listed endpoint is `https://globediscovery.com/mcp` (Streamable HTTP).

## Columns: `climate.csv`

| Column | Type | Description |
|---|---|---|
| `slug` | string | Destination id, used in URLs (`lisbon`, `new-york-city`) |
| `name` | string | Destination name |
| `country` | string | Country or territory name |
| `region` | string | One of Europe, Asia, Middle East, Africa, North America, South America, Oceania |
| `lat`, `lng` | number | Coordinates (WGS84) used for modelled data and daylight |
| `month` | integer | 1–12 |
| `weather_score` | integer | 0–100 weather score for the month (see below) |
| `high_c` | number | Average daily high, °C |
| `low_c` | number | Average daily low, °C |
| `rain_mm` | integer | Average total precipitation in the month, mm |
| `rainy_days` | number | Average number of days with precipitation (at least 1 mm, or the station's national definition) |
| `sunshine_hours` | number | Monthly sunshine hours where available. **Empty** means missing, not zero. The score uses solar energy as a fallback where available |
| `daylight_hours` | number | Hours from sunrise to sunset on a typical day of the month (0 = polar night, 24 = midnight sun) |
| `source` | string | Station table or model (Climate-Data.org or NASA POWER). See JSON for the reference. |
| `sea_surface_c` | number | Offshore monthly mean, 176 destinations only. Empty means unavailable. |
| `sea_source`, `sea_period` | string | [NOAA OISST v2.1 via NOAA PSL](https://psl.noaa.gov/data/gridded/data.noaa.oisst.v2.highres.html), 1991–2020. Not a beach forecast. |

## Fields: `destinations.json`

Top level: `license`, `attribution`, `count`, `destinations[]`. Each destination has:

| Field | Description |
|---|---|
| `slug`, `name`, `country`, `country_code` (ISO 3166-1 alpha-2), `region`, `lat`, `lng` | Identity and location |
| `wikidata` | Wikidata item id (e.g. `Q597`) |
| `url` | Destination page on globediscovery.com |
| `best_months` | Month names within 6 points of the destination's top score (at most three) |
| `climate_source` | Type, cleaned station name or model dataset, and source URL |
| `sea_source`, `months[].sea_surface_c` | Offshore grid cell within 35 km, reference period and monthly means in °C, or null |
| `airports`, `airport_source` | [OurAirports](https://ourairports.com/data/) codes, names, coordinates and straight-line distance in km from the destination reference point |
| `months[]` | 12 objects: `month`, `weather_score`, `verdict` (great/good/mixed/poor), `high_c`, `low_c`, `high_f`, `low_f`, `rain_mm`, `rainy_days`, `sunshine_hours`, `daylight_hours`, `humidity_pct`, `share_days_30c_plus` |
| `visitor_information` | Optional visitor information URL |
| `visitor_demand` | Matching area record from `seasonality.json`, or null when not covered |
| `updated` | Date the destination was last updated |

## Visitor demand: `seasonality.json`

Join `destinations[].area_code` to `areas[].code` and use `slug` to link to the climate data. The area record includes `scope`, `period`, `unit`, `reference`, `peak_month` and 12 `months`. For each month, `percent_below_peak` is 100 times one minus the ratio of `average_per_day` to the largest daily average in that series, rounded to a whole percent.

- Globe Discovery calculations from Eurostat [tour_occ_nin2m](https://ec.europa.eu/eurostat/databrowser/view/tour_occ_nin2m/default/table?lang=en) and [tour_occ_nim](https://ec.europa.eu/eurostat/databrowser/view/tour_occ_nim/default/table?lang=en), extracted 2026-12-13. We summed guest nights (I551-I553, all origins) by calendar month across 2023-2025 and divided by days in those months, including leap day, rounding to the nearest whole night per day. Coverage: 101 regional and 14 national destination mappings. See [Eurostat reuse terms](https://ec.europa.eu/eurostat/help/copyright-notice).
- US National Park Service: [Yosemite](https://www.nps.gov/yose/planyourvisit/visitation.htm) (2010-2024) and [Yellowstone](https://www.nps.gov/yell/planyourvisit/visitationstats.htm) (2014-2018). Published monthly average visits divided by average days in that month over the source period.

Compare months within one area only. Do not sum shared areas across destinations or combine visits with nights. These are not unique visitors, crowds at individual sights, occupancy, prices or forecasts. The [shortlist](https://globediscovery.com/shoulder-season) excludes national series. Demand does not affect the weather score.

For holiday dates and selected events, see the separate [travel calendar](https://globediscovery.com/api/v1/calendar.json). The climate snapshot does not include these listings.

## Sources and method

From the [methodology page](https://globediscovery.com/methodology):

| Figure | Source | Period |
|---|---|---|
| Average highs and lows, rainfall and rainy days | Station or modelled Climate-Data.org tables via Wikipedia, or NASA POWER estimates | Varies by station and metric; NASA POWER 2015–2024 |
| Sunshine hours | Station tables where reported | Varies |
| Share of days at 30 °C or more, humidity, solar energy | NASA POWER daily satellite and reanalysis data | 2015–2024 |
| Daylight hours | Calculated astronomically for the destination's coordinates | — |

`source` is a destination-level label, not a guarantee that every field is a station observation. Check `climate_source` in the JSON for the corresponding reference. A station may be outside the city centre, and gridded estimates may miss local differences, especially on coasts and in mountains.

### The weather score

The score measures how pleasant a month is for sightseeing-style travel. The formula is the same for every place:

- **50% temperature comfort.** Full marks when the average daily high is 21–28 °C, falling linearly to zero at 5 °C and at 38 °C.
- **30% dryness.** The worse of two measures: rainy days (4 or fewer = full marks, 18 or more = zero) and total monthly rainfall (60 mm or less = full marks, 260 mm or more = zero). That way a monsoon month with heavy but infrequent downpours still scores low.
- **20% sunshine.** Monthly sunshine hours (300 or more = full marks, 60 or fewer = zero). Where sunshine hours aren't published, satellite solar energy is used instead.
- **Up to −15 for muggy heat**, when the average high is above 25 °C and relative humidity above 70%.

In code (`lerp(v, a, b)` is the position of `v` between `a` and `b`, clamped to 0–1):

```text
t     = hi < 21 ? lerp(hi, 5, 21) : hi > 28 ? 1 − lerp(hi, 28, 38) : 1
d     = 1 − max(lerp(rainy_days, 4, 18), lerp(rain_mm, 60, 260))
s     = lerp(sunshine_hours, 60, 300)            # or lerp(solar kWh/m²/day, 1.5, 6.5) when sunshine is missing
muggy = (hi > 25 and humidity > 70) ? 15 · lerp(hi, 25, 33) · lerp(humidity, 70, 88) : 0
score = round(clamp((50·t + 30·d + 20·s − muggy) / 100, 0, 1) · 100)
```

| Score | Verdict |
|---|---|
| 80–100 | Great |
| 65–79 | Good |
| 45–64 | Mixed |
| 0–44 | Poor |

**What the score doesn't capture:** crowds, prices, festivals, sea temperature and personal taste. A ski trip or a monsoon-season rainforest visit will score "poor" and can still be wonderful.

## Example queries

**pandas:** the best places in Europe in October with highs of at least 20 °C:

```python
import pandas as pd
df = pd.read_csv('climate.csv')
(df[(df.region == 'Europe') & (df.month == 10) & (df.high_c >= 20)]
   .sort_values('weather_score', ascending=False)
   [['name', 'country', 'weather_score', 'high_c', 'rainy_days']].head(10))
```

**DuckDB / SQL:** each destination's best month:

```sql
SELECT name, country, arg_max(month, weather_score) AS best_month, max(weather_score) AS best_score
FROM 'climate.csv'
GROUP BY ALL
ORDER BY best_score DESC;
```

**jq:** the best months for one place:

```bash
jq -r '.destinations[] | select(.slug == "kyoto") | .best_months | join(", ")' destinations.json
```

**curl:** one destination, live:

```bash
curl -s https://globediscovery.com/api/v1/destinations/lisbon.json | jq '.months[] | {month, weather_score, high_c}'
```

If you load the live URLs from Python with `urllib` (which `pandas.read_csv(url)` uses), set a User-Agent: `pd.read_csv(url, storage_options={'User-Agent': 'pandas'})`.

## Citation

Plain text:

> Globe Discovery (2026). *Globe Discovery travel climate dataset: monthly climate normals and weather scores for 368 travel destinations* (Version 2026.12.20) [Data set]. https://globediscovery.com/data. Licensed under CC BY-SA 4.0.

BibTeX:

```bibtex
@misc{globediscovery_climate_2026,
  author       = {{Globe Discovery}},
  title        = {Globe Discovery travel climate dataset: monthly climate normals and weather scores for 368 travel destinations},
  year         = {2026},
  howpublished = {\url{https://globediscovery.com/data}},
  note         = {Version 2026.12.20. Licensed under CC BY-SA 4.0},
}
```

Machine-readable citation: [`CITATION.cff`](CITATION.cff).

## On the site

- [Open dataset](https://globediscovery.com/data) and [methodology](https://globediscovery.com/methodology)
- [Best time to visit Europe: month by month](https://globediscovery.com/guides/best-time-to-visit-europe)
- [Where is warm in winter? December to February](https://globediscovery.com/guides/warm-winter-destinations)
- [Destinations where timing matters most](https://globediscovery.com/guides/when-timing-matters-most)
- [Rainy season calendar for popular tropical destinations](https://globediscovery.com/guides/rainy-season-calendar)
- [The sunniest destinations in the world, ranked by hours of sunshine](https://globediscovery.com/guides/sunniest-destinations-in-the-world)
- [Destinations with good weather all year round](https://globediscovery.com/guides/year-round-destinations)
- [The best beach destination for every month](https://globediscovery.com/guides/best-beach-destinations-by-month)
- [The best months to travel in 2027, by the numbers](https://globediscovery.com/guides/best-months-to-travel-2027)

## Corrections

When reporting a discrepancy, include the destination slug, month, field, package version and source you compared it with.
