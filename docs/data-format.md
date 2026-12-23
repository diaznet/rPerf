# rPerf — Aircraft Data Format (CSV)

rPerf uses **CSV** as its single data format for importing and exporting aircraft performance data. One file can contain multiple aircraft. The app uses this data to interpolate takeoff and landing distances for any combination of weight, pressure altitude, and temperature.

## File Structure

- One header row with column names
- One data row per performance point
- Aircraft metadata and correction factors are repeated on every row
- Rows with the same `aircraftId` (or `registration` if no `aircraftId`) are grouped into one aircraft
- Fields can be left empty when not applicable (defaults to `0` for distances)

## Columns

| Column | Required | Description |
|--------|----------|-------------|
| `aircraftId` | No | Unique ID (rows with same ID grouped into one aircraft) |
| `registration` | Yes | Aircraft registration (e.g. `F-RPRF`) |
| `name` | Yes | Aircraft type name |
| `mtowKg` | Yes | Maximum takeoff weight in kg |
| `grassPenaltyPercentIfNoGrassData` | No | Grass penalty % when no grass-specific data exists |
| `runwayType` | Yes | `concrete` or `grass` |
| `weightKg` | Yes | Weight for this data point in kg |
| `pressureAltitudeFt` | Yes | Pressure altitude in feet |
| `temperatureC` | Yes | Outside Air Temperature (OAT) in °C |
| `takeoffGroundRollM` | No | Takeoff ground roll in meters |
| `takeoffOver50M` | No | Takeoff distance over 50 ft (15 m) obstacle in meters |
| `landingGroundRollM` | No | Landing ground roll in meters |
| `landingOver50M` | No | Landing distance over 50 ft (15 m) obstacle in meters |
| `headwindTO%/kt` | No | Headwind takeoff correction %/kt |
| `tailwindTO%/kt` | No | Tailwind takeoff correction %/kt |
| `headwindLDG%/kt` | No | Headwind landing correction %/kt |
| `tailwindLDG%/kt` | No | Tailwind landing correction %/kt |
| `slopeTO%/%` | No | Slope takeoff correction %/% |
| `slopeLDG%/%` | No | Slope landing correction %/% |

## Temperature

The `temperatureC` column contains the absolute OAT in °C as found in POH performance tables. The app stores and interpolates on OAT directly, the same axis as the POH chart; there is no conversion.

## Distances

All distances are in meters. You only need to fill in the distances you have — leave others empty (don't write `0`). A distance left empty everywhere shows as "no data" in the app, never as 0 m. The app supports four distance types:

- `takeoffGroundRollM` — takeoff ground roll
- `takeoffOver50M` — takeoff distance to clear 50 ft / 15 m obstacle
- `landingGroundRollM` — landing ground roll
- `landingOver50M` — landing distance from 50 ft / 15 m obstacle

## Runway Types

`runwayType` accepts `concrete` or `grass`. When grass is selected and a distance has no grass data, the concrete value is used with the aircraft's grass penalty percentage. If no grass penalty is set, that distance is an error.

## Correction Factors

Correction factors define how wind and slope affect distances. They can vary per data point — the interpolation engine interpolates them alongside distances.

| Column | Unit | Description |
|--------|------|-------------|
| `headwindTO%/kt` | %/kt | Takeoff distance reduction per knot of headwind |
| `tailwindTO%/kt` | %/kt | Takeoff distance increase per knot of tailwind |
| `headwindLDG%/kt` | %/kt | Landing distance reduction per knot of headwind |
| `tailwindLDG%/kt` | %/kt | Landing distance increase per knot of tailwind |
| `slopeTO%/%` | %/% | Takeoff distance increase per percent uphill slope |
| `slopeLDG%/%` | %/% | Landing distance decrease per percent uphill slope |

If correction factors are the same for all points, just repeat the same values on every row. The first row's values are used as the aircraft-level default.

## Data Grid Guidelines

The interpolation engine performs trilinear interpolation across **weight × pressure altitude × OAT**, separately for each of the four distances:

- **The data is the envelope.** On every axis, the input must lie between two values present in the data (or on one). Anything outside is refused with an error naming the axis and the available range — the app never clamps or extrapolates.
- Provide a **complete grid**: every combination of your chosen weight, altitude, and temperature values. A hole in the grid makes the conditions around it unavailable.
- Multiple weights supported (e.g., 800, 900, 1000 kg). Weights above the aircraft's MTOW are always refused.
- Temperature grids do not need to be aligned across altitude levels
- A distance published at a single temperature (or weight, or altitude) only works at exactly that value
- More points = more accurate. Typical POH tables: 3–4 weights × 4–6 altitudes × 5–13 temperatures

## Examples

### All 4 distances, concrete + grass (sample-evss.csv)

The POH has one table per ISA deviation (ISA−20 … ISA+20), each printing its own OAT per altitude. Every row carries the OAT printed for its altitude (ISA−20: −5 °C at 0 ft, −11 °C at 2000 ft as printed, −12.9 °C at 4000 ft…), never the sea-level value of the column. Landing uses the flaps I (30°) tables, the longer ones.

```csv
aircraftId,registration,name,mtowKg,grassPenaltyPercentIfNoGrassData,runwayType,weightKg,pressureAltitudeFt,temperatureC,takeoffGroundRollM,takeoffOver50M,landingGroundRollM,landingOver50M,headwindTO%/kt,tailwindTO%/kt,headwindLDG%/kt,tailwindLDG%/kt,slopeTO%/%,slopeLDG%/%
sample-evss,F-RPRF,Evektor SportStar RTC,600,,concrete,600,0,-5,111,316,157,398,,4,,4.5,8,8
sample-evss,F-RPRF,Evektor SportStar RTC,600,,concrete,600,2000,-11,124,355,167,422,,4,,4.5,8,8
sample-evss,F-RPRF,Evektor SportStar RTC,600,,grass,600,0,-5,173,390,203,444,,4,,4.5,8,8
sample-evss,F-RPRF,Evektor SportStar RTC,600,,concrete,600,10000,15.2,271,773,246,623,,4,,4.5,8,8
```

### Partial distances, multi-weight (sample-dr40.csv)

Only takeoff and landing over 50 populated:

```csv
aircraftId,registration,name,mtowKg,grassPenaltyPercentIfNoGrassData,runwayType,weightKg,pressureAltitudeFt,temperatureC,takeoffGroundRollM,takeoffOver50M,landingGroundRollM,landingOver50M,headwindTO%/kt,tailwindTO%/kt,headwindLDG%/kt,tailwindLDG%/kt,slopeTO%/%,slopeLDG%/%
sample-dr40,F-DR40,DR400 140b,1000,15,concrete,800,4000,-20,,385,,427,1.8,5,1.8,5,,
sample-dr40,F-DR40,DR400 140b,1000,15,concrete,900,4000,-20,,492,,468,1.8,5,1.8,5,,
sample-dr40,F-DR40,DR400 140b,1000,15,concrete,1000,4000,-20,,625,,509,1.8,5,1.8,5,,
```

### Per-point correction factors (sample-da20.csv)

Different wind corrections at different altitudes/weights:

```csv
aircraftId,registration,name,mtowKg,grassPenaltyPercentIfNoGrassData,runwayType,weightKg,pressureAltitudeFt,temperatureC,takeoffGroundRollM,takeoffOver50M,landingGroundRollM,landingOver50M,headwindTO%/kt,tailwindTO%/kt,headwindLDG%/kt,tailwindLDG%/kt,slopeTO%/%,slopeLDG%/%
sample-da20,F-DA20,DA20-C1,800,15,concrete,800,0,15,394,507,202,415,2.51,3.64,,4,,
sample-da20,F-DA20,DA20-C1,800,15,concrete,800,2000,15,470,611,,,2.05,3.41,,4,,
sample-da20,F-DA20,DA20-C1,800,15,concrete,800,4000,15,560,750,,,2,3.29,,4,,
```

## Sample Files

Available in `plane_samples/` and loadable from the app via Import → Sample aircraft:

| File | Aircraft | Weights | Distances | Runway types |
|------|----------|---------|-----------|--------------|
| `sample-evss.csv` | Evektor SportStar RTC | 600 | All 4 | concrete + grass |
| `sample-dr40.csv` | DR400 140b | 800, 900, 1000 | TO over 50 + LDG over 50 | concrete |
| `sample-da20.csv` | Diamond DA-20 | 600 to 800 every 20 | TO ground roll + TO over 50 + LDG (800 kg, standard temperature) | concrete |
