*-------------------------------------------------------------------------------
* Main module of CPM - the Carbon Price Module
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


*-------------------------------------------------------------------------------
* 0. INITIALIZE loop-control parameters and and carbon prices			  
*-------------------------------------------------------------------------------
* DO NOT CHANGE these scalar values 
scalar loop = 1		 				// Iterations counter (should = 1)
scalar Setup = 2 	 				// Self-updating, should = 2, ratcheting scalar as model searches for: (=2) upper bounds, (=1) lower bounds, (=0) solution 
scalar TaxStop=0	 				// Should = 0. If CapTrade=0 (so, policy is tax) then TaxStop will reset to '1' below so that model will not iterate   
									// Initial TaxStop value must be '0' so that model will allow emissions tax responses to be calculated.

gen CarbonPr07 = 0					// For use in PctRedux, Ag Sequest, and Int'l Offsets calculations, based on regr coeffs fitted to $2007 prices


*-------------------------------------------------------------------------------
*	Begin iteration loop: apply carbon tax or discover market allowance price 
*
*-------------------------------------------------------------------------------
while ((abs($CBw - $BankGoal) > 0.002) & TaxStop == 0) {	
		// CBw is convergence criterion: banked allowances in PolicyTargetYr 
		// must be within $CBw of goal).
		// If CarbonTax > 0 then TaxStop = 1 and loop will not iterate

scalar list loop    				// report iteration number to user's screen 



*-------------------------------------------------------------------------------
* 1. Set or update CARBON PRICE 
* 		to current-iteration CPw value if cap-and-trade, else to CTax.
*
*-------------------------------------------------------------------------------
replace CarbonPrice = ($CPw * ($CapTrade == 1) * (Year >= $StartYr)) * (1+${Discount})^(Year - $StartYr + 1) + ///
					   CTax*($CapTrade == 0) 

replace CarbonPr07 = CarbonPrice * $Convert07	




*-------------------------------------------------------------------------------
* 2. Update ARC ELASTICITIES if Carbon Price is evolving.
*
*-------------------------------------------------------------------------------
if $CapTrade == 1 {
capture drop ElastElec ElastTrans ElastComp										// avoids "var already defined" on subsequent passes

	replace ElasPolicy_Elec = $ElecElasCoeff_b + ///
							  $ElecElasCoeff_c * ln(Spline_T1 + 1) + ///
							2*$ElecElasCoeff_d * ln(ECoCO2Util + CarbonPrice) * ln(Spline_T1 + 1) + ///
							2*$ElecElasCoeff_e * ln(ECoCO2Util + CarbonPrice) * ln(Spline_T2 + 1)
	replace ElasPolicy_Transp = $TranspElasCoeff_b + ///
							  2*$TranspElasCoeff_c * ln(ECoCO2Transp + CarbonPrice) * ln(Spline_T1 + 1) + ///
								$TranspElasCoeff_d * ln(Spline_T2 + 1)
	replace ElasPolicy_Comp = $CompElasCoeff_b + ///
							   $CompElasCoeff_c * ln(Spline_T1 + 1) + ///
							 2*$CompElasCoeff_d * ln(ECoCO2Comp + CarbonPrice) * ln(Spline_T1 + 1) + ///
							 2*$CompElasCoeff_e * ln(ECoCO2Comp + CarbonPrice) * ln(Spline_T2 + 1)
	egen ElastElec = rowmean(ElasBAU_Elec  ElasPolicy_Elec)
		replace ElastElec = LDCMult * ElastElec
	egen ElastTrans = rowmean(ElasBAU_Transp ElasPolicy_Transp)
	egen ElastComp = rowmean(ElasBAU_Comp ElasPolicy_Comp)

	replace ElastAll = LDCMult * ln((CO2Electricity_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Util)^ElastElec - 1) + ///
						CO2Transport_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Transp)^ElastTrans - 1) + ///
						CO2Comp_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Comp)^ElastComp - 1)) / ///
						EnergyCO2Emissions_HybridBL + 1) / ln(1 + (CarbonPrice + 0.00001) / ECoCO2)
* 						Adding " + 0.00001" to CarbonPrice to prevent ln(0)
}	
/* NOTES: These elasticities are predicted emissions reductions 2012-2060 based on 
	regr coeffs fitted in the elasticity-estimation exercise using inputs from 
	EMF models (2019). 	The min(equation,1) limits the predicted percent reduction 
	to 1 (or 100%). The log(CarbonPrice+0.00001) guards against taking log(0).
	For CO2 emissions, we take (time-varying) price responses directly from the 
	predictions of the EMF models. 
	(CBO chooses a central est from the dozen+ EMF models). */
	
	
	
*-------------------------------------------------------------------------------
*  3. Calculate COVERED EMISSIONS policy responses
*
* 		Prefix 'Priced_' refers to priced, covered emissions
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
* 		Covered CO2 emissions
*-------------------------------------------------------------------------------
replace Priced_totGHG = 0																	// Placeholder, will be replaced with a sum
replace Priced_NRGCO2 = EnergyCO2Emissions_Covered * (1 + CarbonPrice / ECoCO2)^ElastAll    // Energy-Related CO2 emissions 
replace Priced_elecCO2 = CO2Electricity_Covered * (1 + CarbonPrice * ///
						(1-ETRelec * $AfterTaxCPrice) / ECoCO2Util)^ElastElec				// Electricity CO2 
replace Priced_transpCO2 = CO2Transport_Covered * (1 + (CarbonPrice - ///
						   cond(_n == 1, 0, (CarbonPrice-CarbonPrice[_n-1]) * ($PriceSigLag / 12) ) ) * ///
						  (1 - ETRtrans * $AfterTaxCPrice) / ECoCO2Transp)^ElastTrans		// 'cond' prevents (CarbonPrice - CPrice[_n-1]) evaluating to '.' for _n = 1						  
replace Priced_compCO2 = CO2Comp_Covered * (1 + CarbonPrice * (1-ETRothr * $AfterTaxCPrice) / ///
						ECoCO2Comp)^ElastComp												// Comp CO2 
replace Priced_othGHG = 0																	// Placeholder, Other GHG subtotal 
replace Priced_otherNECO2 = CO2OtherNE_Covered * (1 + CarbonPrice/ECoCO2)^ElastAll			// Other non-Energy CO2 
replace Priced_agCO2 = CO2Ag_Covered * (1 + CarbonPrice * (1-ETRothr * $AfterTaxCPrice) /  ///
						ECoCO2Comp)^ElastComp											    // Ag CO2 

/* NOTE: these calculations reflect the approximation 
		 Emiss’ = Emiss * (1 + %deltaP)^(elasticity)

Taking logs and rearranging, elasticity = ln(1 + %dEmiss) / ln(1 + %dP),
which approximates %dEmiss / %dP for small dEmiss and dP.

In out-years, if %dP is high, formula diverges somewhat from actual value.
For instance, with $50 carbon tax increasing at 2% real, approximation diverges
by ~6% over 10 years (actual collections ~6% less than calculated by formula).

CPM uses approximation to avoid out-of-bounds predictions of delta emissions,
e.g. decreases of more than 100% in out-years with high price deltas and 
     price elasticities (e.g. |e| > 2 in electricity market). 
*/



*-------------------------------------------------------------------------------
* 		Pseudo-elasticities for non-CO2 emissions (and for CO2Ag in CHAgForest)
*
*		Notes on functional form: "min([equation],1)" limits predicted % reduction to <=100%. 
*								  "log(CarbonPr07+0.01)" guards against taking log(0). 
*-------------------------------------------------------------------------------
*	Note: CHLandfill1...CHLandfill6, etc. are fitted regression coefficients based on $2007 prices
replace PctReduxCHLandfill = (Year>=$StartYr) * min(exp($CHLandfill6 + ///
	$CHLandfill1 * log(CarbonPr07 + 0.01) + $CHLandfill2 * log(Year - $PAnnounceYr) + /// 
	$CHLandfill3 * log(CarbonPr07 + 0.01) * log(Year - $PAnnounceYr) + ///
	$CHLandfill4 * log(Year - $PAnnounceYr)^2 + $CHLandfill5 * log(CarbonPr07 + 0.01)^2),1)
									 
replace PctReduxCHCoalmine = (Year>=$StartYr) * min(exp($CHCoalmine6 + ///
	$CHCoalmine1 * log(CarbonPr07 + 0.01) + $CHCoalmine2 * log(Year - $PAnnounceYr) + /// 
	$CHCoalmine3 * log(CarbonPr07 + 0.01) * log(Year - $PAnnounceYr) + ///
	$CHCoalmine4 * log(Year - $PAnnounceYr)^2 + $CHCoalmine5 * ///
	log(CarbonPr07 + 0.01)^2),1) * (1 - 0.5 * $WeakFugCH4Incents)

replace PctReduxCHNatGas = (Year>=$StartYr) * min(exp($CHNatGas6 + $CHNatGas1 * ///
	log(CarbonPr07 + 0.01) + $CHNatGas2 * log(Year - $PAnnounceYr) + /// 
	$CHNatGas3 * log(CarbonPr07 + 0.01) * log(Year - $PAnnounceYr) + ///
	$CHNatGas4 * log(Year - $PAnnounceYr)^2 + $CHNatGas5 * ///
	log(CarbonPr07 + 0.01)^2),1) * (1 - 0.5 * $WeakFugCH4Incents)

replace PctReduxNOAdipic = (Year>=$StartYr) * min(exp($NOAdipic6 + ///
	$NOAdipic1 * log(CarbonPr07 + 0.01) + $NOAdipic2 * log(Year - $PAnnounceYr) + /// 
	$NOAdipic3 * log(CarbonPr07 + 0.01) * log(Year - $PAnnounceYr) + ///
	$NOAdipic4 * log(Year - $PAnnounceYr)^2 + $NOAdipic5 * log(CarbonPr07 + 0.01)^2),1)
									 
replace PctReduxCHAgForest = (Year>=$StartYr) * min(exp($CHAgForest6 + ///
	$CHAgForest1 * log(CarbonPr07 + 0.01) + $CHAgForest2 * log(Year - $PAnnounceYr) + /// 
	$CHAgForest3 * log(CarbonPr07 + 0.01) * log(Year - $PAnnounceYr) + ///
	$CHAgForest4 * log(Year - $PAnnounceYr)^2 + $CHAgForest5 * log(CarbonPr07 + 0.01)^2),1)
									 
replace PctReduxHFCs = (Year>=$StartYr) * min(exp($HFC6 + $HFC1 * log(CarbonPr07 * ///
	$TaxPctFLgas * $FLgasesCovered + 0.01) + $HFC2 * log(Year - $PAnnounceYr) + /// 
	$HFC3 * log(CarbonPr07 * $TaxPctFLgas * $FLgasesCovered + 0.01) * ///
	log(Year - $PAnnounceYr) + $HFC4 * log(Year - $PAnnounceYr)^2 + /// 
	$HFC5 * log(CarbonPr07 * $TaxPctFLgas * $FLgasesCovered + 0.01)^2),1)
									 
replace PctReduxPFCs = (Year>=$StartYr) * min(exp($PFCs6 + $PFCs1 * log(CarbonPr07 * ///
	$TaxPctFLgas * $FLgasesCovered + 0.01) + $PFCs2 * log(Year - $PAnnounceYr) + /// 
	$PFCs3 * log(CarbonPr07 * $TaxPctFLgas * $FLgasesCovered + 0.01) * ///
	log(Year - $PAnnounceYr) + $PFCs4 * log(Year - $PAnnounceYr)^2 + /// 
	$PFCs5 * log(CarbonPr07 * $TaxPctFLgas * $FLgasesCovered + 0.01)^2),1)

* THESE Percent Redux values apply only to NON-CO2 emissions. 


   

*-------------------------------------------------------------------------------
* 		Covered non-CO2 emissions
*		PctRedux is predicted emiss reduction (2012-2060) from regr coeffs 
*				 fitted in elasticity estimation using EMF model data (2019)
*-------------------------------------------------------------------------------
* Methane
replace Priced_CH4 = 0														// Placeholder, CH4 subtotal (will be replaced with a sum)
replace Priced_CH4landfill = CH4Landfill_Covered*(1 - PctReduxCHLandfill)	
replace Priced_CH4coal = CH4CoalMines_Covered*(1 - PctReduxCHCoalmine)		
replace Priced_CH4NGoil = CH4NatGasOil_Covered*(1 - PctReduxCHNatGas)       
replace Priced_CH4stnmobl = CH4StatMobile_Covered   								
replace Priced_CH4landuse = CH4LandUse_Covered   								
replace Priced_CH4other = (CH4Other_Covered + N2OAg_Covered)*(1 - PctReduxCHAgForest) - N2OAg_Covered	
replace Priced_CH4Ag = CH4Ag_Covered*(1 - PctReduxCHAgForest)				
		
* Nitrous oxide
replace Priced_N2O = 0														// Placeholder, N2O subtotal (will be replaced with a sum)
replace Priced_N2OAg = N2OAg_Covered*(1 - PctReduxCHAgForest)				
replace Priced_N2Ostnmobl = N2OStatMobile_Covered											
replace Priced_N2Oadipic = N2OAdipicNitricAcid_Covered*(1 - PctReduxNOAdipic)				
replace Priced_N2Olanduse = N2OLandUse_Covered   								
replace Priced_N2Oother = N2Oother_Covered
* gases with high global-warming potential (hiGWP)
replace Priced_hiGWP = 0													// Placeholder, high GWP gases subtotal (will be replaced with a sum)
replace Priced_gwpHFC = GWPHFCs_Covered*(1 - PctReduxHFCs)					// HFCs (hydrofluorocarbons, including hfc23 and ozone-depleting substitutes)
replace Priced_gwpPFC = GWPPFCs_Covered*(1 - PctReduxPFCs)					// PFCs (perfluorocarbons) 
replace Priced_gwpSF6 = GWPSF6_Covered*(1 - PctReduxPFCs)					// SF6 (sulfur hexafluoride) 
replace Priced_gwpNF3 = GWPNF3_Covered*(1 - PctReduxPFCs)					// NF3 (nitrogen trifluoride) 


* Replace placeholders with totals over covered emissions groups
egen Priced_hiGWPe = rowtotal(Priced_gwpHFC Priced_gwpPFC Priced_gwpSF6 Priced_gwpNF3)
egen Priced_N2Oe = rowtotal(Priced_N2OAg Priced_N2Ostnmobl Priced_N2Oadipic Priced_N2Olanduse Priced_N2Oother)
egen Priced_CH4e = rowtotal(Priced_CH4landfill Priced_CH4coal Priced_CH4NGoil Priced_CH4stnmobl ///
							Priced_CH4landuse Priced_CH4other Priced_CH4Ag)
replace Priced_hiGWP = Priced_hiGWPe
replace Priced_N2O = Priced_N2Oe
replace Priced_CH4 = Priced_CH4e
* note - in above code, and similar below, the 'egen VARe' commands followed by 'replace VAR' and 'drop VARe' commands
*		 keeps these vars in a fixed order needed for putmata command below. Do not replace this method with the
*		 'capture drop' method used on Priced_AgEmiss because it would change that variable ordering.

egen Priced_othGHGe = rowtotal(Priced_agCO2 Priced_otherNECO2 Priced_CH4 Priced_N2O Priced_hiGWP)
replace Priced_othGHG = Priced_othGHGe

if $Sector == 1 {  
	egen Priced_NRGCO2e = rowtotal(Priced_elecCO2 Priced_transpCO2 Priced_compCO2)
	replace Priced_NRGCO2 = Priced_NRGCO2e  								
	drop Priced_NRGCO2e
} 

egen Priced_totGHGe = rowtotal(Priced_NRGCO2 Priced_othGHG)
replace Priced_totGHG = Priced_totGHGe

drop Priced_hiGWPe Priced_N2Oe Priced_CH4e Priced_othGHGe Priced_totGHGe
* END, replace COVERED placeholders with totals over emissions groups

capture drop Priced_AgEmiss														// avoids "var already defined" on subsequent passes
egen Priced_AgEmiss = rowtotal(Priced_CH4Ag Priced_N2OAg Priced_agCO2)		

* read updated Stata variables back into corresponding mata matrix.
* WARNING: the range given in this command depends on variable ORDER. Do not drop or re-create variables inside that range.
putmata CoverEmPriced = (Priced_totGHG-Priced_gwpNF3 Priced_AgEmiss), replace
* Note: CoveredEmiss matrix has fewer members (19 vs 23) bc no subtotals for CH4 N2O GWP etc.

*-------------------------------------------------------------------------------
*  4. Calculate *UN*COVERED EMISSIONS policy responses
*
* 		Prefix 'UnPriced_' refers to uncovered priced emissions
*-------------------------------------------------------------------------------

*-------------------------------------------------------------------------------
* 		Uncovered CO2 emissions
*-------------------------------------------------------------------------------
replace UnPriced_totGHG = 0														   // Placeholder, Total GHG (will be replaced with a sum)
replace UnPriced_NRGCO2 = (Year >= $StartYr) * EnergyCO2Emissions_NotCovered*(1 - ///
						  (1 + CarbonPrice/ECoCO2)^ElastAll)					   // Energy-Related CO2 emissions 
replace UnPriced_elecCO2 = 0													   // Electricity CO2 [no uncovered emissions]
replace UnPriced_transpCO2 = 0													   // Transportation CO2 [no uncovered emissions] 
replace UnPriced_compCO2 = 0													   // Comp CO2  [no uncovered emissions]
replace UnPriced_othGHG = 0														   // Placeholder, Other GHG subtotal 
replace UnPriced_agCO2 = (Year >= $StartYr) * CO2Ag_NotCovered*(1 -               ///
							(1 + CarbonPrice/ECoCO2Comp)^ElastComp)		           // Ag CO2
replace UnPriced_otherNECO2 = (Year >= $StartYr) * CO2OtherNE_NotCovered*(1 -     ///
							(1 + CarbonPrice/ECoCO2)^ElastAll)					   // Other (non-Ag) Non-Energy CO2


*-------------------------------------------------------------------------------
* 		Uncovered non-CO2 emissions
*		PctRedux is predicted emiss reduction (2012-2060) from regr coeffs 
*				 fitted in elasticity estimation using EMF model data (2019)
*-------------------------------------------------------------------------------
* Methane
replace UnPriced_CH4 = 0														// Placeholder, CH4 subtotal1 (will be replaced with a sum)
replace UnPriced_CH4landfill = CH4Landfill_NotCovered * PctReduxCHLandfill			
replace UnPriced_CH4coal = CH4CoalMines_NotCovered * PctReduxCHCoalmine			
replace UnPriced_CH4NGoil = CH4NatGasOil_NotCovered * PctReduxCHNatGas 			
replace UnPriced_CH4stnmobl = 0	
replace UnPriced_CH4landuse = 0		
replace UnPriced_CH4Ag = CH4Ag_NotCovered * PctReduxCHAgForest					
replace UnPriced_CH4other = (CH4Other_NotCovered + N2OAg_NotCovered) * PctReduxCHAgForest	
* Nitrous oxide
replace UnPriced_N2O = 0														// Placeholder, N2O subtotal 
replace UnPriced_N2OAg = 0														
replace UnPriced_N2Ostnmobl = 0													
replace UnPriced_N2Oadipic = N2OAdipicNitricAcid_NotCovered * PctReduxNOAdipic	
replace UnPriced_N2Olanduse = 0   								
replace UnPriced_N2Oother = 0														
* gases with high global-warming potential (hiGWP)
replace UnPriced_hiGWP = 0														// Placeholder, high GWP gases subtotal 
replace UnPriced_gwpHFC = GWPHFCs_NotCovered*PctReduxHFCs * (1 - $HFCoffsets)
replace UnPriced_gwpPFC = GWPPFCs_NotCovered * PctReduxPFCs								 
replace UnPriced_gwpSF6 = GWPSF6_NotCovered * PctReduxPFCs								 
replace UnPriced_gwpNF3 = GWPNF3_NotCovered * PctReduxPFCs								 

* Replace placeholders with totals over UNcovered emissions groups
egen UnPriced_hiGWPe = rowtotal(UnPriced_gwpHFC UnPriced_gwpPFC UnPriced_gwpSF6 UnPriced_gwpNF3)
egen UnPriced_N2Oe = rowtotal(UnPriced_N2OAg UnPriced_N2Ostnmobl UnPriced_N2Oadipic UnPriced_N2Olanduse UnPriced_N2Oother)
egen UnPriced_CH4e = rowtotal(UnPriced_CH4landfill UnPriced_CH4coal UnPriced_CH4NGoil UnPriced_CH4stnmobl ///
							  UnPriced_CH4landuse UnPriced_CH4other UnPriced_CH4Ag)
replace UnPriced_hiGWP = UnPriced_hiGWPe
replace UnPriced_N2O = UnPriced_N2Oe
replace UnPriced_CH4 = UnPriced_CH4e
* note - in above code, and similar below, the 'egen VARe' commands followed by 'replace VAR' and 'drop VARe' commands
*		 keeps these vars in a fixed order needed for putmata command below. Do not replace this method with the
*		 'capture drop' method used on Priced_AgEmiss because it would change that variable ordering.

egen UnPriced_othGHGe = rowtotal(UnPriced_agCO2 UnPriced_otherNECO2 UnPriced_CH4 UnPriced_N2O UnPriced_hiGWP)
replace UnPriced_othGHG = UnPriced_othGHGe

if $Sector == 1 {
	egen UnPriced_NRGCO2e = rowtotal(UnPriced_elecCO2 UnPriced_transpCO2 UnPriced_compCO2)

    if "$ReplaceNRG" == "1" {
*       ERROR GUARD: sector variables must hold real values before they may overwrite the aggregate.
*			 		 Note, no sector analysis is currently being done for UnCoverEmPriced to produce non-zero values for those vars.
        quietly count if Year >= $StartYr & UnPriced_NRGCO2 != 0 & abs(UnPriced_NRGCO2e) < 1e-12
        if r(N) > 0 {
            display as error "CPM ERROR: UnPriced_NRGCO2 is non-zero in " r(N) " year(s), but its sector components are currently assigned zeros."
            display as error "Replacing UnPriced_NRGCO2 with those zeros would overwrite a non-zero uncovered energy-CO2 response."
            display as error "Assign non-zero sector-level values here or set ReplaceNRG = 0 in set_parameters.do."
            exit 459
        }

        replace UnPriced_NRGCO2 = UnPriced_NRGCO2e
    }

	drop UnPriced_NRGCO2e
}  

capture drop UnPriced_AgEmiss
egen UnPriced_AgEmiss = rowtotal(UnPriced_CH4Ag UnPriced_N2OAg UnPriced_agCO2)

egen UnPriced_totGHGe = rowtotal(UnPriced_NRGCO2 UnPriced_othGHG)
replace UnPriced_totGHG = UnPriced_totGHGe

drop UnPriced_hiGWPe UnPriced_N2Oe UnPriced_CH4e UnPriced_othGHGe UnPriced_totGHGe
* END, replace placeholders with totals over UNcovered emissions groups

* read the updated Stata variables back into the corresponding mata matrix.
* WARNING: the range given in this command depends on variable ORDER. Do not drop or re-create variables inside that range.
putmata UnCoverEmPriced = (UnPriced_totGHG-UnPriced_gwpNF3 UnPriced_AgEmiss), replace
* Note: UnCoveredEmiss matrix has fewer members (19 vs 23) bc no subtotals for CH4 N2O GWP etc.


*-------------------------------------------------------------------------------
*  5. Calculate U.S. AG SEQUESTRATION (for DOMESTIC OFFSETS) and INT'L OFFSETS
*
*-------------------------------------------------------------------------------
* Price responses are in metric tons of CO2
replace AgSequest = min(exp($COAgForest6 + $COAgForest1 * log(CarbonPr07 + 0.01) + ///
	$COAgForest2 * log(Year - $PAnnounceYr) + $COAgForest3 * log(CarbonPr07 + 0.01) * ///
	log(Year - $PAnnounceYr) + $COAgForest4 * log(Year - ${PAnnounceYr})^2 + /// 
	$COAgForest5 * log(CarbonPr07 + 0.01)^2), $MaxAgSequest)

* Offsets are cap / trade emissions reductions by uncovered emitters who 
*	 wish to sell the resulting offsets to covered emitters.
replace IntlForestOffsets = IntlForestMult * max(exp($IntlForest6 + /* ln(IntlForestMult) + */ ///
	$IntlForest1 * log(CarbonPr07 / IntlOffConv - 5 + 0.01) + $IntlForest2 * log(Year - $PAnnounceYr) + ///
	$IntlForest3 * log(CarbonPr07 / IntlOffConv - 5 + 0.01) * log(Year - $PAnnounceYr) + /// 
	$IntlForest4 * log(Year - ${PAnnounceYr})^2 + $IntlForest5 * log(CarbonPr07 / ///
	IntlOffConv - 5 + 0.01)^2),0)
/* IntlForestMult is an INTERCEPT SHIFTER; can appear as either " + ln(IntlForestMult" within exp() function 
	OR as "IntlForestMult * " outside of exp() function. 
	Takes % values ranging from $IntlForestFirstYr to $IntlForestMaxEPA, rising each year by 
	(Year - $StartYr - $IntlDelay) / ($PolicyTargetYr - $StartYr - $IntlDelay)
		So ln(IntlForestMult)<0. (NOTE - in Stata terms like (A / B - C + D), 
		the ratio A / B is evaluated first, then C subtracted, then D added on.) */

replace IntlNonForestOffsets = IntlNonForestMult * max(exp($IntlNonForest6 + /* ln(IntlNonForestMult) + */ ///
	$IntlNonForest1 * log(CarbonPr07 / IntlOffConv - 5 + 0.01) + $IntlNonForest2 * log(Year - $PAnnounceYr) + ///
	$IntlNonForest3 * log(CarbonPr07 / IntlOffConv - 5 + 0.01) * log(Year - $PAnnounceYr) + /// 
	$IntlNonForest4 * log(Year - $PAnnounceYr)^2 + $IntlNonForest5 * log(CarbonPr07 / ///
	IntlOffConv - 5 + 0.01)^2),0)
* IntlNonForestMult is an intercept shifter.
							
							
* Fail-safe: Zero out values of UnCoverEmPriced for years before StartYr. Values may already all be zero
foreach gas in totGHG NRGCO2 elecCO2 transpCO2 compCO2 othGHG agCO2 otherNECO2 CH4 CH4landfill CH4coal CH4NGoil ///
        CH4stnmobl CH4landuse CH4Ag CH4oth N2O N2OAg N2Ostnmobl N2Oadipic N2Olanduse N2Ooth hiGWP gwpHFC gwpPFC gwpSF6 gwpNF3 { 
  replace UnPriced_`gas' = 0 if Year < $StartYr		
  }
  
* Update the source Stata variables by transferring UnCoverEmPriced's updated values to them
getmata (UnPriced_totGHG UnPriced_NRGCO2 UnPriced_elecCO2 UnPriced_transpCO2 UnPriced_compCO2 ///
		 UnPriced_othGHG UnPriced_agCO2 UnPriced_otherNECO2 UnPriced_CH4 UnPriced_CH4landfill UnPriced_CH4coal ///
		 UnPriced_CH4NGoil UnPriced_CH4stnmobl UnPriced_CH4landuse UnPriced_CH4Ag UnPriced_CH4other ///
		 UnPriced_N2O UnPriced_N2OAg UnPriced_N2Ostnmobl UnPriced_N2Oadipic UnPriced_N2Olanduse UnPriced_N2Oother ///
		 UnPriced_hiGWP UnPriced_gwpHFC UnPriced_gwpPFC UnPriced_gwpSF6 UnPriced_gwpNF3 ///
		 UnPriced_AgEmiss) = UnCoverEmPriced, replace

* Zero out offset-program values for years the program isn't in operation
replace AgSequest = 0 if Year < ${StartYr}				
replace IntlForestOffsets = 0 if Year < ${StartYr}		
replace IntlNonForestOffsets = 0 if Year < ${StartYr}    

* Sum up available domestic offsets	
replace DomOffAvail = min(UnPriced_totGHG + AgSequest, $MaxDomOffsets)   

* Apportion a share of int'l offsets to ROW.
* Increase cap on int'l offsets IF DomOffAvail < $MaxDomOffsets AND < TriggerForMore Intl
replace ROWOffDemand = min((IntlForestOffsets + IntlNonForestOffsets) * ///
							$PctOffsetsToROW, ${MaxROWOffsetDemand})
	
replace AdjMaxIntlOffsets = ($MaxIntlOffsets + (DomOffAvail < $TriggerForMoreIntl) * ///
		min($AddIntlBelowTrigger, max(0,($MaxDomOffsets - DomOffAvail)))) * IntlOffConv

replace IntlOffAvail = min(IntlForestOffsets + IntlNonForestOffsets - ///
						   ROWOffDemand, AdjMaxIntlOffsets)
/*  NOTE:  With $MaxIntlOffsets = 500, 'min' logic for AdjMaxIntlOffsets is: 
			= min(A,max[(B-C),0])*(C<D), where
			  A = 500 $AddIntlBelowTrigger,  B = 1500 $MaxDomOffsets, 
			  C = DomOffAvail,               D = 1500 $TriggerForMoreIntl
		   AdjMax allows 500 more Intl Offsets beyond $MaxIntlOffsets ($AddIntlBelowTrigger) 
		   IFF no more than 1500 DomOffsets are available.
			  For A, B, D as above, the IFF is redundantly enforced: 
			  if DomOffAvail > 1500 then (C<D) **AND** max[(B-C),0] = 0. */

replace TotOffAvail = DomOffAvail + IntlOffAvail / IntlOffConv

*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*  6. Calculate BANKED ALLOWANCES
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
replace bank = (Cap + TotOffAvail - Priced_totGHG)*(Cap > 0)				
/* Cap = Allowances - StratReserve - (any corrections for Petroleum Refining & Manufacturing)
   Before StartYr, bank=0, Cap=0, TotOffAvail=0, but model calculates Priced_totGHG for all obs.
   TotOffAvail = DOMESTIC Offsets + INTL Offsets = (UnPriced_totGHG + AgSequest, up to a cap) + 
										 (Forest + Non-Forest - ROWOffDemand, up to a cap)
Priced_totGHG = U.S. demand for (allowances + offsets) under the carbon price. */

replace CumulativeBank = sum(bank)

scalar LPw = $LPw
scalar CPw = $CPw
scalar UPw = $UPw
scalar LBw = $LBw
scalar CBw = $CBw
scalar UBw = $UBw
scalar list LPw CPw UPw LBw CBw UBw							
* Display scalar values so modeler can observe progress of price-search process on screen

* Update CBw with current value of BANKED ALLOWANCES for PolicyTargetYr
global CBw = CumulativeBank[$PolicyTargetYr - Year[1] + 1]	
* Value in PolicyTargetYr is [PTY - SY + 2]th element of CumulativeBank
* PRICE ADJUSTMENTS (loop iterations) WILL CONTINUE until CBw converges to $BankGoal.

* display "$CBw"

*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*	7. Engage search algorithm on CPw ("Current Price (walk)")
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
* If Setup=2: 
*	search for lower bound price LPw that puts the model's current value of 
*									banked TargetYr allowances below $BankGoal.
   if (($CBw > $BankGoal) & (Setup==2)) {   	// If current (TargetYr banked) > $BankGoal, then
        global CPw = 0.5 * $CPw 			 	// 	cut current price in half so that banked allowances decline
	}
		else {
			if ((0 < $CBw) & ($CBw < $BankGoal) & (Setup==2)) { 		
				global LPw = 0.5 * ${CPw}		// If current no. of (TargetYr banked allowances) < Goal then LPw is low enough @ 0.5*CPw
				global LBw = $CBw 				//   and can set lower bound on TargetYr banked allowances to current value @ CBw
				scalar Setup=1					// Now turn attention to hi price, hi banked allowances
			}
		else {
			if (($CBw < 0) & (Setup==2)) {		// Else if still searching for LPw and CBw is negative, then raise allowance price by 10%
			   global CPw = 1.1 * $CPw
			   }
			 }
		}
	
* If Setup=1: 
*	search for upper bound price UPw that puts the model's current value of 
*									banked TargetYr allowances ABOVE $BankGoal.
   if (($CBw < $BankGoal) & (Setup==1)) {  		// If current (TargetYr banked allowances) < BankGoal, then
        global CPw = 2 * $CPw 					// 	search for upper bound by DOUBLING current price so that banked allowances increase
	}
		else {
			if (($CBw > $BankGoal) & (Setup==1)) { 		
				global UPw = ${CPw}				// If current (TargetYr banked allowances) > Goal then $UPw is high enough
				global UBw = $CBw 				//   and can set upper bound on TargetYr banked allowances to current value @ CBw				 
				scalar Setup=0					// Setup = 0, done looking for upper, lower bounds on allowance prices
			}														
	}


* If Setup=0:
* 	PINCER THE VALUE OF CPw BY [first] RATCHETING THE UPPER OR LOWER BOUNDS (AS NEEDED)...
    if (($CBw <= $BankGoal) & (Setup==0)) {		// Ratchet UP the lower bounds if have too few banked allowances...  
        global LPw = $CPw								
		global LBw = $CBw							
	}
    else {
		if (($CBw > $BankGoal) & (Setup==0)) { 	// Or ratchet DOWN the upper bounds if have too MANY banked allowances.
        global UPw = $CPw												
		global UBw = $CBw									
		}
	}


* ... AND [second, if Setup=0] ADJUSTING THE ALLOWANCE PRICE (current iteration) 
*				BASED ON THE NEW, NARROWER BOUNDS TILL CPw ACHIEVES BANK GOAL...
    if (Setup==0)	{													
        global CPw = ($BankGoal - $LBw)/($UBw - $LBw)*($UPw - $LPw) + ${LPw}	
* Current price = Lower-bound price LPw + {%}*(distance betw UPw & LPw price bounds)
*	{%} is: (dist. betw. $BankGoal & $LBw) relative to (dist. betw $UBw & $LBw allowance bounds)	
        global CBw = ${CBw}			
    }														
* Now return to "while abs(CBw - $BankGoal) > 0.002", re-predict emissions, offsets based on new CPw price.

 

 
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*  8. Update ITERATION COUNTER and return to 'while' statement
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
scalar loop = loop + 1
scalar TaxStop = (1 - ${CapTrade})		
* CapTrade = 0 or 1. If CapTrade = 0 then TaxStop > 0 and price search ends after one pass.
*	 						In that way, price-search algorithm leaves CTax alone.

if $CapTrade == 1 {
	list Year CumulativeBank bank CarbonPrice if ///
	(_n==1 | _n==20 | _n==$PlanningHorizon + 1 | _n==${PlanningHorizon} + 2)	
	* provides user with screen information on carbon-price evolution
	}
}
* End of Stata while loop.
	
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*----------------- END, CARBON PRICE MODEL CALCULATIONS ----------------------
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
*-------------------------------------------------------------------------------
