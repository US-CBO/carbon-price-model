*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
* Read input data
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

import delimited "${InputsPath}\\${InputDataFile}", varnames(1) case(preserve) encoding("utf-8") clear
* Label (header) of first import column is "_varname", which allows next command to proceed without "varname" before the comma.

xpose, clear
*  transpose input data so that years constitute rows, not columns

tsset Year


/*  VARIABLES IN input file:
	GDPDeflator, CPIindex, realGDP
	EIA projections to 2050 (names match row labels in "EIA Baseline" tab, input file): 
		Sectoral and total emissions ("CO2e_" prefixes )of CO2, CH4, N2O, GWP; 
		Energy prices; Energy consumption; Other consumption or production.
	GHG Inventory variables ("_EPA" suffixes),
	Policy coverages (e.g % emissions taxed) for GHG vars, their subtotals & totals,
	Example carbon allowances (from Kerry-Lieberman) for cap/trade:
		Allowances, StratReserve, CCSAllow, CCSMGrowthCutoff, CCSMaxGrowth, 
		TotAdjustsToCoveredEMiss. 
*/


* Add _EPA suffix to data sourced from EPA GHG Inventory (or, from 2026, U Maryland's version of GHG Inventory)
#delimit ;
local GHGinvVarList 
	"GHGTotal CO2Energy co2Elec co2Trans co2Comp CO2NonEnergy co2Ag co2OtherNE 
	CH4Total ch4Landfill ch4Mine ch4OilGasFugits ch4StationMobile ch4LandUse ch4Ag ch4Other 
	N2OTotal n2oAg n2oStationMobile n2oAcid n2oLandUse n2oOther 
	FLgasTotal hfc23 hfcODSother pfc sf6 nf3 
	co2FieldProdn co2Processing co2TransAndStorage co2Distribution co2PetroleumSystems 
	co2CoalMining co2GeoStorage 
	ch4NGExplorAndProdn ch4NGProcessing ch4NGTransAndStorage ch4NGDistribution ch4NGPostMeter
	ch4CoalMining ch4Exploration ch4Production ch4CrudeOilTransport ch4Refining 
	hfcFluorochemProdn hfcElectrncsIndust hfcMagProdnProc hfcOthProdMfrUse
	pfcElectrncsIndust pfcAluminumProdn pfcOthProdMfrUse pfcSubsODS pfcElecTransNDistn pfcFluorochemProdn 
	sf6ElecTransNDistn sf6MagProdnProc 	sf6ElectrncsIndust sf6FluorochemProdn sf6_pfcOthrProdUse 
	nf3FluorochemProdn nf3ElectrncsIndust";
#delimit cr

/* FOR 2026: in local GHGinvVarList, four vars from EPA GHG Inventory (ch4PneumaticVenting,
			 ch4CombustProcUpsets, ch4MiscVentingFugits, ch4WellheadFugits) have all been
			 collapsed into -- ch4Production -- as UMD takes over GHG Inventory from EPA. */ 
			 
local count = wordcount("`GHGinvVarList'")  

* Append EPA suffix to GHG Inventory variables so they're easy to identify in later code:
forvalues i = 1 / `count' {
	local GHGinventory : word `i' of `GHGinvVarList'
	rename `GHGinventory' `GHGinventory'_EPA
						  }


* Note - co2Ag assumes Ag fossil fuel co2 ~39 or ~0.16*("Petroleum - Commercial") in GHG inventory

* Rename illustratively-named input variable to match name used in Stata CRM code
rename TotAdjustsToCoveredEmiss AdjustAllow


* Replace dummy values in GHG Inventory variables with the observed values from initial year
#delimit ;
local GHGinvVars 
	"GHGTotal_EPA CO2Energy_EPA co2Elec_EPA co2Trans_EPA co2Comp_EPA CO2NonEnergy_EPA co2Ag_EPA co2OtherNE_EPA 
	CH4Total_EPA ch4Landfill_EPA ch4Mine_EPA ch4OilGasFugits_EPA ch4StationMobile_EPA ch4LandUse_EPA ch4Ag_EPA ch4Other_EPA 
	N2OTotal_EPA n2oAg_EPA n2oStationMobile_EPA n2oAcid_EPA n2oLandUse_EPA n2oOther_EPA 
	FLgasTotal_EPA hfc23_EPA hfcODSother_EPA pfc_EPA sf6_EPA nf3_EPA 
	co2FieldProdn_EPA co2Processing_EPA co2TransAndStorage_EPA co2Distribution_EPA co2PetroleumSystems_EPA 
	co2CoalMining_EPA co2GeoStorage_EPA 
	ch4NGExplorAndProdn_EPA ch4NGProcessing_EPA ch4NGTransAndStorage_EPA ch4NGDistribution_EPA 
	ch4NGPostMeter_EPA ch4CoalMining_EPA ch4Exploration_EPA ch4Production_EPA ch4CrudeOilTransport_EPA 
	ch4Refining_EPA hfcFluorochemProdn_EPA hfcElectrncsIndust_EPA hfcMagProdnProc_EPA hfcOthProdMfrUse_EPA 
	pfcElectrncsIndust_EPA pfcAluminumProdn_EPA pfcOthProdMfrUse_EPA pfcSubsODS_EPA pfcElecTransNDistn_EPA 
	pfcFluorochemProdn_EPA sf6ElecTransNDistn_EPA sf6MagProdnProc_EPA sf6ElectrncsIndust_EPA 
	sf6FluorochemProdn_EPA sf6_pfcOthrProdUse_EPA nf3FluorochemProdn_EPA nf3ElectrncsIndust_EPA 
	GHGTotal_PctCovered co2Energy_PctCovered co2Elec_PctCovered co2Trans_PctCovered co2Comp_PctCovered 
	co2Ag_PctCovered co2OtherNE_PctCovered ch4Total_PctCovered ch4Landfill_PctCovered ch4Mine_PctCovered 
	ch4OilGasFugits_PctCovered ch4StationMobile_PctCovered ch4LandUse_PctCovered ch4Ag_PctCovered 
	ch4Other_PctCovered n2oTotal_PctCovered n2oAg_PctCovered n2oStationMobile_PctCovered 
	n2oAcid_PctCovered n2oLandUse_PctCovered n2oOther_PctCovered FLgasTotal_PctCovered"; 
#delimit cr

/* FOR 2026: in local GHGinvVars, four vars from EPA GHG Inventory (ch4PneumaticVenting_EPA,
			 ch4CombustProcUpsets_EPA, ch4MiscVentingFugits_EPA, ch4WellheadFugits_EPA) have all been
			 collapsed into -- ch4Production_EPA -- as UMD takes over GHG Inventory from EPA. */ 

local count = wordcount("`GHGinvVars'")  
forvalues i = 1 / `count' {
	local GHGinventory : word `i' of `GHGinvVars'
	replace `GHGinventory' = `GHGinventory'[1]		// GHG Inventory data are in [1]; set all other columns to value in [1].
	 }
