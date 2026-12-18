*-------------------------------------------------------------------------------
* Get emissions totals
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


*--------------------------------------------------------------------------------------------
* After calculating Other Sector emissions, adjust covered Electricity-Sector CO2 emissions 
*	for any add-on policies. * (see bottom of module for note.)
*--------------------------------------------------------------------------------------------
replace CO2Electricity_Covered = CO2Electricity_Covered - AdjustAllow


* Calculate COVERED- and NOT-COVERED EMISSIONS CATEGORY TOTALS
egen cehiGWPe = rowtotal(GWPHFCs_Covered GWPPFCs_Covered GWPSF6_Covered GWPNF3_Covered)
egen  ceN2Oe = rowtotal(N2OAg_Covered N2OStatMobile_Covered N2OAdipicNitricAcid_Covered N2OLandUse_Covered N2Oother_Covered)
egen ceCH4e = rowtotal(CH4Landfill_Covered CH4CoalMines_Covered CH4NatGasOil_Covered CH4StatMobile_Covered CH4LandUse_Covered CH4Ag_Covered CH4Other_Covered)

gen HiGWP_Covered = cehiGWPe
gen N2O_Covered = ceN2Oe
gen CH4_Covered = ceCH4e

egen ceothGHGe = rowtotal(CO2Ag_Covered CO2OtherNE_Covered CH4_Covered N2O_Covered HiGWP_Covered)

gen OtherGHG_Covered = ceothGHGe

if $Sector == 1 {	
	egen EnergyCO2Emissions_Coverede = rowtotal(CO2Electricity_Covered CO2Transport_Covered CO2Comp_Covered)
	replace EnergyCO2Emissions_Covered = EnergyCO2Emissions_Coverede
	drop EnergyCO2Emissions_Coverede
}

egen eTotGHGEmiss_Covered = rowtotal(EnergyCO2Emissions_Covered OtherGHG_Covered)
* Note that CO2Ag is in OtherGHG and NOT in EnergyCO2 (Electricity + Transport + {Comp[osite] = residential + commercial + industrial})

replace TotGHGEmiss_Covered = eTotGHGEmiss_Covered


* Calculate sub-totals and totals of NotCovered emissions. Only needed if cap/trade
egen ncehiGWPe = rowtotal(GWPHFCs_NotCovered GWPPFCs_NotCovered GWPSF6_NotCovered GWPNF3_NotCovered)
egen  nceN2Oe = rowtotal(N2OAg_NotCovered N2OStatMobile_NotCovered N2OAdipicNitricAcid_NotCovered N2OLandUse_NotCovered N2Oother_NotCovered)
egen nceCH4e = rowtotal(CH4Landfill_NotCovered CH4CoalMines_NotCovered CH4NatGasOil_NotCovered CH4StatMobile_NotCovered CH4LandUse_NotCovered ///
						CH4Ag_NotCovered CH4Other_NotCovered)

gen HiGWP_NotCovered = ncehiGWPe
gen N2O_NotCovered = nceN2Oe
gen CH4_NotCovered = nceCH4e

egen nceothGHGe = rowtotal(CO2Ag_NotCovered CO2OtherNE_NotCovered CH4_NotCovered N2O_NotCovered HiGWP_NotCovered)

gen OtherGHG_NotCovered = nceothGHGe

if $Sector == 1 {	
	egen EnergyCO2Emissions_NotCoverede = rowtotal(CO2Electricity_NotCovered CO2Transport_NotCovered CO2Comp_NotCovered)
	replace EnergyCO2Emissions_NotCovered = EnergyCO2Emissions_NotCoverede
	drop EnergyCO2Emissions_NotCoverede
}
egen eTotGHGEmiss_NotCovered = rowtotal(EnergyCO2Emissions_NotCovered OtherGHG_NotCovered)

replace TotGHGEmiss_NotCovered = eTotGHGEmiss_NotCovered

drop cehiGWPe ceN2Oe ceCH4e ceothGHGe eTotGHGEmiss_Covered ncehiGWPe nceN2Oe nceCH4e nceothGHGe eTotGHGEmiss_NotCovered

putmata CoveredEmiss = (TotGHGEmiss_Covered-GWPNF3_Covered), replace	// Read updated Stata variables back into CoveredEmiss.
																		// Not technically necessary because CoveredEmiss not invoked further.
