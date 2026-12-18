*-------------------------------------------------------------------------------
* Get hybrid baselines
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

* Create HYBRID BASELINES for EPA GHG Inventory subtotals from EIA's projected rates of change
#delimit ;
local GHGinvList 
	"co2Elec_EPA co2Trans_EPA co2Comp_EPA CO2NonEnergy_EPA co2Ag_EPA co2OtherNE_EPA
	ch4Landfill_EPA ch4Mine_EPA ch4OilGasFugits_EPA ch4StationMobile_EPA ch4LandUse_EPA ch4Ag_EPA ch4Other_EPA 
	n2oAg_EPA n2oStationMobile_EPA n2oAcid_EPA n2oLandUse_EPA n2oOther_EPA 
	hfc23_EPA hfcODSother_EPA pfc_EPA sf6_EPA nf3_EPA";

* BELOW: co2Comp in EPA GHGi (above) is called CO2_OtherCalculated in EIA (below) 						;
* 		 CO2_OtherCalculated is basis for projecting co2Comp 											;
*		 CH4_Other appears twice, as basis for ch4Ag and ch4Other										;
* 		 CO2_NonEnergy appears thrice: as bases for projecting CO2NonEnergy, co2Ag, and co2Other  		;
*		 NOTE: ANY COMMENTS (like this one!) within "#delimit [semi-colon]" MUST END IN A SEMI-COLON 	;
local EIAprojList 
	"CO2_ElecPower CO2_TranspCalculated CO2_OtherCalculated CO2_NonEnergy CO2_NonEnergy CO2_NonEnergy 
	CH4_Landfill CH4_CoalMine CH4_NatGasOil CH4_StatMobile CH4_LandUse CH4_Other CH4_Other
	N2O_Ag N2O_StatMobile N2O_AdipicNitricAcid N2O_LandUse N2O_Other 
	GWP_HFC23 GWP_OthHFCandODS GWP_PFCs GWP_SF6 GWP_NF3";

local HybridList 
	"CO2Electricity_HybridBL CO2Transport_HybridBL CO2Comp_HybridBL CO2NonEnergy_HybridBL
	CO2Ag_HybridBL CO2OtherNE_HybridBL CH4Landfill_HybridBL CH4CoalMines_HybridBL
	CH4NatGasOil_HybridBL CH4StatMobile_HybridBL CH4LandUse_HybridBL CH4Ag_HybridBL CH4Other_HybridBL
	N2OAg_HybridBL N2OStatMobile_HybridBL N2OAdipicNitricAcid_HybridBL N2OLandUse_HybridBL N2Oother_HybridBL 
	GWPHFC23_HybridBL GWPOthHFCandODS_HybridBL GWPPFCs_HybridBL GWPSF6_HybridBL GWPNF3_HybridBL";
#delimit cr

local count = wordcount("`GHGinvList'")  
local count2 = wordcount("`EIAprojList'")  
local count3 = wordcount("`HybridList'")  

* ensure all three lists have same number of variables:
assert `count' - `count2' + `count3' - `count'  == 0


* GENERATE HYBRID BASELINES:
gen EIGratio = 0		// needed for creation of a constant used in extension of projection past 2050
forvalues i = 1 / `count' {
	local GHGinventory : word `i' of `GHGinvList'
	local EIAprojection : word `i' of `EIAprojList'
	local HybridBL : word `i' of `HybridList'
	gen `HybridBL' = `GHGinventory' * `EIAprojection' / `EIAprojection'[1]

* create a ten-year average-emissions-intensity-growth ratio for use in projecting emissions past 2050
	replace EIGratio  = (`HybridBL' / realGDP) / (l10.`HybridBL' / l10.realGDP)
	summarize EIGratio if Year == 2050		// only using 2050-vs-2040 (l10) ratio for projection
	local EIG2050r = r(mean)				// value changes for each emissions variable
* extend projected emissions to 2051-2060 using projected GDP as basis
	forval yr = 2051/2060 {
			replace `HybridBL' = (l.`HybridBL' * realGDP / l.realGDP) * (`EIG2050r')^0.1 if Year == `yr'
						   }
}
drop EIGratio


* Compile SUB-TOTALS and TOTALS.
gen EnergyCO2Emissions_HybridBL = CO2Electricity_HybridBL + CO2Transport_HybridBL + CO2Comp_HybridBL
gen TotMethaneEmiss_HybridBL = CH4Landfill_HybridBL + CH4CoalMines_HybridBL + CH4NatGasOil_HybridBL + ///
							   CH4StatMobile_HybridBL + CH4LandUse_HybridBL + CH4Ag_HybridBL + CH4Other_HybridBL
gen TotNitrousOxideEmiss_HybridBL = N2OAg_HybridBL + N2OStatMobile_HybridBL + ///
							 N2OAdipicNitricAcid_HybridBL + N2OLandUse_HybridBL + N2Oother_HybridBL 
gen HiGWPGasEmiss_HybridBL = GWPHFC23_HybridBL + GWPOthHFCandODS_HybridBL + ///
						   GWPPFCs_HybridBL + GWPSF6_HybridBL + GWPNF3_HybridBL
gen OtherGHGEmissions_HybridBL	= CO2NonEnergy_HybridBL + TotMethaneEmiss_HybridBL + ///
						  TotNitrousOxideEmiss_HybridBL + HiGWPGasEmiss_HybridBL
gen TotGHGEmiss_HybridBL = EnergyCO2Emissions_HybridBL + OtherGHGEmissions_HybridBL
gen AgEmiss_HybridBL = N2OAg_HybridBL + CH4Ag_HybridBL + CO2Ag_HybridBL

* Create hybrid baselines for "Associated Emissions" of CH4, CO2
*	Assoc CO2 emiss come from prod'n, storage, & transport of oil & gas, and of captured carbon. Fugitive CO2 from coal mining is excluded.
* Note, "gen CO2AssocEmiss_HybridBL" creates matrix of constants reflecting values in EPA GHG inventory.
gen CO2AssocEmiss_EPA = co2FieldProdn_EPA + co2Processing_EPA + co2TransAndStorage_EPA + ///
					  co2Distribution_EPA + co2PetroleumSystems_EPA + co2GeoStorage_EPA
gen CO2AssocEmiss_HybridBL = CO2AssocEmiss_EPA * CO2NonEnergy_HybridBL / CO2NonEnergy_HybridBL[1]

* Unlike CO2AssocEmiss, no need to first create _EPA version as sum of components: ch4OilGasFugits_EPA is that sum, a vector of constants.
gen CH4AssocEmiss_HybridBL = (CH4CoalMines_HybridBL * ch4CoalMining_EPA / CH4CoalMines_HybridBL[1]) + ///
							 (CH4NatGasOil_HybridBL * ch4OilGasFugits_EPA / CH4NatGasOil_HybridBL[1])
/* 						ch4OilGasFugits_EPA is: ch4NGExplorAndProdn_EPA + ch4NGProcessing_EPA + ch4NGTransAndStorage_EPA + ///
						   ch4NGDistribution_EPA + ch4NGPostMeter_EPA + ch4Exploration_EPA + ch4Production_EPA + ///
						   ch4CrudeOilTransport_EPA + ch4Refining_EPA, where ch4Production_EPA collapses the former
						{ch4PneumaticVenting_EPA, ch4CombustProcUpsets_EPA, ch4MiscVentingFugits_EPA, ch4WellheadFugits_EPA}  
						-- THESE 4 VARS were collapsed in 2026 when UMD took over GHG Inventory from EPA*/ 
						  
* Combine HFC sources into a single hybrid baseline
gen GWPHFCs_HybridBL = GWPHFC23_HybridBL + GWPOthHFCandODS_HybridBL

drop GWPHFC23_HybridBL GWPOthHFCandODS_HybridBL
