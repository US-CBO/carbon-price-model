*-------------------------------------------------------------------------------
* Get covered emissions
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

* Add Total GHGs and Energy CO2 emissions to Hybrid-baseline list of emissions
#delimit ;
* semi-colons necessary in the putmata statements because the lists are several lines long;
local FullHybridList 
	"TotGHGEmiss_HybridBL EnergyCO2Emissions_HybridBL CO2Electricity_HybridBL 
	CO2Transport_HybridBL CO2Comp_HybridBL CO2Ag_HybridBL CO2OtherNE_HybridBL 
	CH4Landfill_HybridBL CH4CoalMines_HybridBL CH4NatGasOil_HybridBL CH4StatMobile_HybridBL CH4LandUse_HybridBL
	CH4Ag_HybridBL CH4Other_HybridBL N2OAg_HybridBL N2OStatMobile_HybridBL N2OAdipicNitricAcid_HybridBL 
	N2OLandUse_HybridBL N2Oother_HybridBL GWPHFCs_HybridBL GWPPFCs_HybridBL GWPSF6_HybridBL GWPNF3_HybridBL";
* Above: CO2NonEnergy_HybridBL replaced w CO2Ag and CO2OtherNE ("Other Non-Energy"). Below: same;

* List policy-coverage percentages; 
* 	(percent of specified emissions expected to be subject to tax or cap);
local PctCoveragesList 
	"GHGTotal_PctCovered co2Energy_PctCovered co2Elec_PctCovered 
	 co2Trans_PctCovered co2Comp_PctCovered co2Ag_PctCovered co2OtherNE_PctCovered 
	 ch4Landfill_PctCovered ch4Mine_PctCovered ch4OilGasFugits_PctCovered ch4StationMobile_PctCovered ch4LandUse_PctCovered 
	 ch4Ag_PctCovered ch4Other_PctCovered n2oAg_PctCovered n2oStationMobile_PctCovered n2oAcid_PctCovered 
	 n2oLandUse_PctCovered n2oOther_PctCovered hfc_PctCovered pfc_PctCovered sf6_PctCovered nf3_PctCovered";


* Create indicator for "Fluorinated Gases Are To Be Taxed" - prevents, in CPM module, non-zero FL elasticities if FL not taxed.
* 		There is no analogous indicator for "Fugitives to be Taxed" b/c some fugs add to base emissions, for which elasticities are always needed.
global FLgasesCovered = (FLgasTotal_PctCovered > 0);

putmata ProjectedEmiss = (`FullHybridList');
putmata PctCoverages = (`PctCoveragesList');
#delimit cr
* semi-colons necessary in the putmata statements because the lists are several lines long;

mata:
	CoveredEmiss = ProjectedEmiss :* PctCoverages		// Perform element-by-element multiplication.
													 	// For true (row*column) matrix multiplication, use "*" operator.
	mata drop PctCoverages											
	
	NonCoveredEmiss = ProjectedEmiss - CoveredEmiss
end
/* to view and verify: 
mata
	CoveredEmiss
end
*/

* create Stata variables from those mata column vectors
getmata (TotGHGEmiss_Covered EnergyCO2Emissions_Covered CO2Electricity_Covered ///
		 CO2Transport_Covered CO2Comp_Covered /*CO2NonEnergy_Covered*/ CO2Ag_Covered CO2OtherNE_Covered  ///
		 CH4Landfill_Covered CH4CoalMines_Covered CH4NatGasOil_Covered CH4StatMobile_Covered ///
		 CH4LandUse_Covered CH4Ag_Covered CH4Other_Covered N2OAg_Covered N2OStatMobile_Covered N2OAdipicNitricAcid_Covered ///
		 N2OLandUse_Covered N2Oother_Covered GWPHFCs_Covered GWPPFCs_Covered GWPSF6_Covered GWPNF3_Covered) = CoveredEmiss
		 
getmata (TotGHGEmiss_NotCovered EnergyCO2Emissions_NotCovered CO2Electricity_NotCovered ///
		 CO2Transport_NotCovered CO2Comp_NotCovered /*CO2NonEnergy_NotCovered*/ CO2Ag_NotCovered CO2OtherNE_NotCovered  ///
		 CH4Landfill_NotCovered CH4CoalMines_NotCovered CH4NatGasOil_NotCovered CH4StatMobile_NotCovered ///
		 CH4LandUse_NotCovered CH4Ag_NotCovered CH4Other_NotCovered N2OAg_NotCovered N2OStatMobile_NotCovered ///
		 N2OAdipicNitricAcid_NotCovered N2OLandUse_NotCovered N2Oother_NotCovered GWPHFCs_NotCovered ///
		 GWPPFCs_NotCovered GWPSF6_NotCovered GWPNF3_NotCovered) = NonCoveredEmiss
