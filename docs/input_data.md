# Input data

The model reads a single CSV file, specified by `InputDataFile` in `RUN_MODEL.do` and stored in the `inputs` folder. Each row of that input file is a variable; each column (excluding col A) is a year (column A holds the variable names). Cell A1 must contain the label `_varname`. The rest of row 1 can contain user notes if desired. (These are ignored by Stata.) Row 2 holds the `Year` variable. The data are transposed after being read by the Stata model, so that years become rows. The complete list of 189 variables is given in the appendix at the end of this document.

For the 2026 edition of the model, the input data cover 2024 through 2060. The first year (2024 for 2026 runs) is the base year: GHG Inventory emissions and policy coverage percentages are entered for that year, and the baseline projections are scaled from it. (By convention, the base year is the year of the latest GHG Inventory data.) `StartYr` must be later than the base year. The cap-and-trade code assumes that the data begin exactly one year before `StartYr`. EIA-based variables are provided through 2050, and the model fills in 2051 through 2060 itself, extending baseline emissions and the costs of embedded CO2 using projected GDP and the average growth rates of 2040 to 2050.

The input file is named `CPM_InputData20yy.csv`, where `yy` is the publication year of the source data. It contains the following groups of variables:

* **Macroeconomic data:** the GDP price index (the "deflator"), the CPI-U (used to adjust a carbon tax for inflation, as legislation typically specifies), and real GDP, from CBO's long-term economic projections (www.cbo.gov/data/budget-economic-data). The projections are extended to 2060 using the average growth rate of the previous decade. The 2026 version of CPM uses CBO's projections from February 2026.

* **Energy projections:** Energy Information Administration (EIA) Annual Energy Outlook (AEO) Reference Case projections of emissions, energy prices, and energy consumption, through 2050 (www.eia.gov/outlooks/aeo/tables_ref.php). (The 2026 version of CPM uses the April 2026 edition of the Outlook.)

* **GHG Inventory:** starting-year emissions by gas and source. The variables are given a suffix of `_EPA` when the model reads them. Beginning with the 2026 version, the inventory comes from the University of Maryland's version of the U.S. GHG Inventory, which replaced the one published by the Environmental Protection Agency. [Mausami Desai and others, *Greenhouse Gas Inventory and Analysis for the United States: 1990-2024*, Center for Global Sustainability, University of Maryland, College Park (2026)](https://ghgi.cgs.umd.edu/Web%20Content/Chapters/GHGIA_FullReport_2026_v2.pdf)

* **Policy coverage:** the percentage of each emissions category covered by the policy (given by variables with a suffix of `_PctCovered`).

* **Allowances:** for cap-and-trade runs, the schedule of allowances, the strategic reserve, and related adjustments. Adjust the values of these parameters to reflect proposed or simulated cap-and-trade legislation.

All GHG Inventory emissions and coverage percentages in the input file are values for the first year of data; the model copies those values into all other years and uses EIA's projections to determine how emissions change over time. Policy coverage does not vary by year unless explicitly specified, as for example in `ExcludeGasoline` policy runs.

Before the model runs, it checks that the two "_CheckZero" values in the input file are zero. Those zero values affirm that no fugitive CO2 emissions are subject to the simulated policy, nor emissions of gases not covered by a standard carbon tax. (Were either condition violated in the input data, the model would stop with an error message.)

## Appendix: variables in the input data file

The input data contain the following variables, one per row, in column A. Cell A1 holds the label `_varname`, the rest of row 1 is empty, and row 2 holds the `Year` variable. The names are case sensitive.

**Time and macroeconomic variables** (4 variables)

`Year` is the time index. The other three series come from CBO's long-term economic projections.

```
Year, GDPDeflator, CPIindex, realGDP
```

**Cap-and-trade allowance variables** (6 variables)

`TotAdjustsToCoveredEmiss` is renamed `AdjustAllow` when read. The three `CCS` variables are not currently used.

```
Allowances, StratReserve, CCSAllow, CCSMGrowthCutoff, CCSMaxGrowth, TotAdjustsToCoveredEmiss
```

**EIA energy prices, consumption, and CO2 by fuel** (46 variables)

Used to calculate the cost of embedded CO2 and the baseline emissions projections.

```
Electricity_Quads, InputsElecGen_Quads, Price_Electricity, AvPrice_Propane,
TotEnergyCons_LiqPetrolGas, AvPrice_E85, TotEnergyCons_E85, AvPrice_MotrGas, TotEnergyCons_MotrGas,
AvPrice_JetFuel, TotEnergyCons_JetFuel, AvPrice_DistFuelOil, TotNonUtilEnergyCons_DistFuelOil,
AvPrice_ResidualFuelOil, TotNonUtilEnrgyCons_ResidFuelOil, DelivPetrolNonUtil_Quads,
ElecPwr_DistFuelOil, TotUtilEnergyCons_DistFuelOil, ElecPwr_ResidualFuelOil,
TotUtilEnrgyCons_ResidualFuelOil, Petrol_Utilities, Indus_Propane, Qty_LiqPetrolGasFeedstocks,
EnergyPric_PetrochemFeedstocks, Qty_PetrochemFeedstocks, EnergyPric_AsphaltRoadOil,
Qty_AsphaltRoadOil, CO2_Petroleum, TotCons_NatGas, NatGas_Utils, PriceUtilities_NatGas,
PriceToAll_NatGas, DelFeedstocks_NatGas, PriceFeedstocks_NatGas, CO2_NatGas, AvPriceAll_MetallCoal,
TotEnergyCons_MetallCoal, AvPriceAll_OtherCoal, TotEnergyCons_OtherCoal, Resident_Coal, Comm_Coal,
Indus_Coal, PriceCoal_Utils, DelCoal_Utils, CO2_Coal, CO2_TotFossFuelCalculate
```

**EIA CO2 emissions by sector** (7 variables)

```
CO2_EnergyRelated, CO2_ElecPower, CO2_Transp, CO2_TranspInclInElec, CO2_TranspCalculated,
CO2_OtherCalculated, CO2_NonEnergy
```

**EIA non-CO2 emissions** (16 variables)

`GWP_` variables are emissions of fluorinated gases in CO2-equivalent units.

```
CH4_Landfill, CH4_CoalMine, CH4_NatGasOil, CH4_StatMobile, CH4_LandUse, CH4_Other, N2O_Ag,
N2O_StatMobile, N2O_AdipicNitricAcid, N2O_LandUse, N2O_Other, GWP_HFC23, GWP_OthHFCandODS, GWP_PFCs,
GWP_SF6, GWP_NF3
```

**EIA CO2-equivalent emissions by sector and fuel** (5 variables)

```
CO2e_ElecPowerPetroleum, CO2e_ElecPowerNatGas, CO2e_ElecPowerCoal, CO2e_TranspoPetroleum,
CO2e_TranspoNatGas
```

**EIA transportation prices and consumption** (17 variables)

```
EnrgPricTransp_Propane, EnrgPricTransp_E85, EnrgPricTransp_MotrGas, EnrgPricTransp_JetFuel,
EnrgPricTransp_Diesel, EnrgPricTransp_ResidualFuelOil, EnrgPricTransp_NatGas,
EnrgConsTransp_Propane, EnrgConsTransp_E85, EnrgConsTransp_MotrGas, EnrgConsTransp_JetFuel,
EnrgConsTransp_Diesel, EnrgConsTransp_ResidualFuelOil, EnrgConsTransp_Hydrogen,
EnrgConsTransp_OthrPetroleum, EnrgConsTrans_PipelnDistnFuelNG, EnrgConsTransp_CNGLNG
```

**GHG Inventory emissions (starting-year values)** (62 variables)

The model adds the suffix `_EPA` to each of these names when it reads them, and sets all years to the first-year value.

```
GHGTotal, CO2Energy, co2Elec, co2Trans, co2Comp, CO2NonEnergy, co2Ag, co2OtherNE, CH4Total,
ch4Landfill, ch4Mine, ch4OilGasFugits, ch4StationMobile, ch4LandUse, ch4Ag, ch4Other, N2OTotal,
n2oAg, n2oStationMobile, n2oAcid, n2oLandUse, n2oOther, FLgasTotal, hfc23, hfcODSother, pfc, sf6,
nf3, co2FieldProdn, co2Processing, co2TransAndStorage, co2Distribution, co2PetroleumSystems,
co2CoalMining, co2GeoStorage, ch4NGExplorAndProdn, ch4NGProcessing, ch4NGTransAndStorage,
ch4NGDistribution, ch4NGPostMeter, ch4CoalMining, ch4Exploration, ch4Production,
ch4CrudeOilTransport, ch4Refining, hfcFluorochemProdn, hfcElectrncsIndust, hfcMagProdnProc,
hfcOthProdMfrUse, pfcElectrncsIndust, pfcAluminumProdn, pfcOthProdMfrUse, pfcSubsODS,
pfcElecTransNDistn, pfcFluorochemProdn, sf6ElecTransNDistn, sf6MagProdnProc, sf6ElectrncsIndust,
sf6FluorochemProdn, sf6_pfcOthrProdUse, nf3FluorochemProdn, nf3ElectrncsIndust
```

**Policy coverage percentages** (22 variables)

Share of each emissions category covered by the policy.

```
GHGTotal_PctCovered, co2Energy_PctCovered, co2Elec_PctCovered, co2Trans_PctCovered,
co2Comp_PctCovered, co2Ag_PctCovered, co2OtherNE_PctCovered, ch4Total_PctCovered,
ch4Landfill_PctCovered, ch4Mine_PctCovered, ch4OilGasFugits_PctCovered, ch4StationMobile_PctCovered,
ch4LandUse_PctCovered, ch4Ag_PctCovered, ch4Other_PctCovered, n2oTotal_PctCovered, n2oAg_PctCovered,
n2oStationMobile_PctCovered, n2oAcid_PctCovered, n2oLandUse_PctCovered, n2oOther_PctCovered,
FLgasTotal_PctCovered
```

**Emissions check cells** (2 variables)

```
co2Fugitives_CheckZero, NonCTaxNonFugGases_CheckZero
```

**Other** (2 variables)

Below, a pair of variables used by CPM to align inflation-adjusted dollars to the same base year.

```
AEOPriceYear, GDPDeflator_07
```
