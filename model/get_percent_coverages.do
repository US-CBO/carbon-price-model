*-------------------------------------------------------------------------------
* Define covered emissions
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

/* NOTE - 
	This module handles only *direct* taxation of additional emissions. 
	For *indirect* taxation of CO2 and/or CH4 fugitives -- reflecting past legislation 
	that instructed regulators to adjust the statutory tax rate specified in that 
	legislation so that the effect on emissions would be *as if* those fugitives 
	were directly taxed (though the tax would not apply to them). The 
	logic needed to implement that provision is complex and has only appeared in one
	proposed law, so has not been coded into the Stata implementation of CPM. (The logic 
	prevents the 'indirect' logic from being applied if 'direct' taxation is activated.) */
	

*--------------------------------------------------------------------------------------------
* Calculate baseline emissions covered by carbon tax (using PctCovered from input data set)
*--------------------------------------------------------------------------------------------
* Calculate total covered emissions as Emiss * PctCovered

local EmissList GHGTotal_EPA CO2Energy_EPA co2Elec_EPA co2Trans_EPA co2Comp_EPA ///
				co2Ag_EPA co2OtherNE_EPA CH4Total_EPA ch4Landfill_EPA ch4Mine_EPA ///
				ch4OilGasFugits_EPA ch4StationMobile_EPA ch4LandUse_EPA ///
				ch4Ag_EPA ch4Other_EPA N2OTotal_EPA n2oAg_EPA n2oStationMobile_EPA ///
				n2oAcid_EPA n2oLandUse_EPA n2oOther_EPA FLgasTotal_EPA 
local PctCovList GHGTotal_PctCovered co2Energy_PctCovered co2Elec_PctCovered co2Trans_PctCovered /// 
				co2Comp_PctCovered co2Ag_PctCovered co2OtherNE_PctCovered ch4Total_PctCovered ///
				ch4Landfill_PctCovered ch4Mine_PctCovered ch4OilGasFugits_PctCovered /// 
				ch4StationMobile_PctCovered ch4LandUse_PctCovered ch4Ag_PctCovered ch4Other_PctCovered ///
				n2oTotal_PctCovered n2oAg_PctCovered n2oStationMobile_PctCovered ///
				n2oAcid_PctCovered n2oLandUse_PctCovered n2oOther_PctCovered FLgasTotal_PctCovered 
 

			 
local i = 1
* Loop over the emissions variables
foreach Emiss of local EmissList {
    * Get the corresponding variable from the coverage-percentage list
    local PctCov : word `i' of `PctCovList'
 
    * Calculate covered emissions
    gen Cov_`Emiss' = `Emiss' * `PctCov'

    * Increment the index
    local ++i
			 }
			 
* CPM code assumes that for ch4 fugitives and fluorinated gases, PctCovered = 0 in input data set.
*	ENSURE THAT THIS ASSUMPTION IS NOT VIOLATED (next commands), and reduce affected totals to values they'd have if it were not violated: 
*		(No need to include specific FL gases here bc their PctCovered are calculated below, not read in).
replace Cov_GHGTotal_EPA = Cov_GHGTotal_EPA - Cov_ch4Mine_EPA - Cov_ch4OilGasFugits_EPA - Cov_FLgasTotal_EPA
replace Cov_CH4Total_EPA = Cov_CH4Total_EPA - Cov_ch4Mine_EPA - Cov_ch4OilGasFugits_EPA

* Zero out fugitive and FL coverages to ensure that any values assigned in input file are **NOT** used, but assigned in this module.
local ZeroList Cov_ch4Mine_EPA Cov_ch4OilGasFugits_EPA Cov_FLgasTotal_EPA ///
			   ch4Mine_PctCovered ch4OilGasFugits_PctCovered FLgasTotal_PctCovered
foreach ZOut of local ZeroList {
	replace `ZOut' = 0
	}

	
* For FL gases and ch4 fugitives, PctCovered = 1 are assigned below as required. 
* For co2 fugitives, the coverage is triggered here, but PctCovered depends also on CO2NonEnergy, which is covered by carbon tax.
*	Hence the diff trtment here for co2 fugs (added to CO2NonEnergy) vs ch4 fugs, FL gases (coverage entirely triggered here)
*	PctCovered values in (0,1) are ONLY OKAY IF specified in legislation.

*--------------------------------------------------------------------------------------------
* adjust base Covered Emiss for inclusion of fugitive emissions of CO2, CH4 as directly taxed:
*--------------------------------------------------------------------------------------------
if $CoverFugitives == 1 {
	
* Sum the fugitive emissions that will be covered by policy (NOTE: co2Distribution has = 0 for some years)
* NOTE: These co2 and ch4 fugitive emissions do NOT include agricultural emissions. 
*	If their inclusion (or handling of n2oAg as fugitive) is legislated, analyst must revise this code accordingly.
egen co2OtherFugits = rowtotal(co2FieldProdn_EPA co2Processing_EPA co2TransAndStorage_EPA ///
							   co2Distribution_EPA co2PetroleumSystems_EPA co2CoalMining_EPA co2GeoStorage_EPA)
egen ch4AddlOGFugits = rowtotal(ch4NGExplorAndProdn_EPA ch4NGProcessing_EPA ch4NGTransAndStorage_EPA ///
						ch4NGDistribution_EPA ch4NGPostMeter_EPA ch4Exploration_EPA ///
						ch4Production_EPA ch4CrudeOilTransport_EPA ch4Refining_EPA)
egen CH4TotalFugits = rowtotal(ch4CoalMining_EPA ch4AddlOGFugits)


* Add emissions covered by CoverFugitives policy to emissions covered by base carbon tax
* Note, Cov_ch4OilGasFugits_EPA and Cov_ch4Mine_EPA zeroed out above, just included here as vestiges
replace Cov_co2OtherNE_EPA = Cov_co2OtherNE_EPA + co2OtherFugits
replace Cov_ch4OilGasFugits_EPA = Cov_ch4OilGasFugits_EPA + ch4AddlOGFugits
replace Cov_CH4Total_EPA = Cov_CH4Total_EPA + ch4CoalMining_EPA + ch4AddlOGFugits
replace Cov_GHGTotal_EPA = Cov_GHGTotal_EPA + co2OtherFugits + ch4CoalMining_EPA + ch4AddlOGFugits
replace Cov_ch4Mine_EPA = Cov_ch4Mine_EPA + ch4CoalMining_EPA


* Calculate new initial coverage percentages as covered / total emiss
replace co2OtherNE_PctCovered = Cov_co2OtherNE_EPA / co2OtherNE_EPA
replace ch4OilGasFugits_PctCovered = Cov_ch4OilGasFugits_EPA / ch4AddlOGFugits
replace ch4Total_PctCovered = Cov_CH4Total_EPA / CH4Total_EPA
replace GHGTotal_PctCovered = Cov_GHGTotal_EPA / GHGTotal_EPA
replace ch4Mine_PctCovered  = Cov_ch4Mine_EPA / ch4CoalMining_EPA
	}

	
*--------------------------------------------------------------------------------------------
* adjust base Covered Emiss for inclusion of fluorinated gases as directly taxed:
*--------------------------------------------------------------------------------------------
* NOTE: hfc coverage DOES NOT INCLUDE "HFC: Substitution of Ozone Depleting Substances". 
*		Add that GHG Inventory var to the CSV Stata input matrix AND INCLUDE HERE if ever covered by tax on FL gases.

* initialize coverage percentage for fluorinated gases outside of CoverFLgases loop 
gen hfc_PctCovered = 0
gen pfc_PctCovered = 0
gen sf6_PctCovered = 0
gen nf3_PctCovered = 0

if $CoverFLgases == 1 {

* Sum the fluoride gas emissions that will be covered by policy
egen Cov_FLhfc = rowtotal(hfcFluorochemProdn_EPA hfcElectrncsIndust_EPA hfcMagProdnProc_EPA hfcOthProdMfrUse_EPA)
egen Cov_FLpfc = rowtotal(pfcElectrncsIndust_EPA pfcAluminumProdn_EPA pfcOthProdMfrUse_EPA pfcSubsODS_EPA ///
						 pfcElecTransNDistn_EPA pfcFluorochemProdn_EPA)
egen Cov_FLsf6 = rowtotal(sf6ElecTransNDistn_EPA sf6MagProdnProc_EPA sf6ElectrncsIndust_EPA ///
						 sf6FluorochemProdn_EPA sf6_pfcOthrProdUse_EPA)
egen Cov_FLnf3 = rowtotal(nf3FluorochemProdn_EPA nf3ElectrncsIndust_EPA)

gen Cov_FLgasTotal = Cov_FLhfc + Cov_FLpfc + Cov_FLsf6 + Cov_FLnf3

* Add emissions covered by CoverFLgases policy to baseline covered emissions 
replace Cov_GHGTotal_EPA = Cov_GHGTotal_EPA + Cov_FLgasTotal

* Calculate new initial coverage percentages as covered / total emiss
replace GHGTotal_PctCovered = Cov_GHGTotal_EPA / GHGTotal_EPA
replace FLgasTotal_PctCovered = Cov_FLgasTotal / FLgasTotal_EPA
replace hfc_PctCovered = Cov_FLhfc / (hfc23_EPA + hfcODSother_EPA)
replace pfc_PctCovered = Cov_FLpfc / pfc_EPA
replace sf6_PctCovered = Cov_FLsf6 / sf6_EPA
replace nf3_PctCovered = Cov_FLnf3 / nf3_EPA
	}
