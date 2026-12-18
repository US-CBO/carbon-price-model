*-------------------------------------------------------------------------------
* Calculate elasticities
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


*	Calculate Arc Elasticities using regr coeffs fitted to EMF 2018 estimates
*	  See set_parameters.do and CBO Working Paper 2021-16, 
*	  "How CO2 Emissions Would Respond to a Tax or Allowance Price: An Update" 
*			by Ron Gecan		

* Revise initial CarbonPrice if CTax > 0 in calculate_carbon_tax.do
gen CarbonPrice = ($CPw * ($CapTrade == 1) * (Year >= $StartYr)) * (1+${Discount})^(Year - $StartYr + 1) + ///
					   CTax*($CapTrade == 0) 

* create splines used in fitted equations for arc elasticities
gen Spline_T1 = max(0, min(Year - $StartYr + 1,9))			// = 1 at StartYr, + 1/year, max 9
gen Spline_T2 = max(0, Year - $StartYr + 1 - Spline_T1)		// = 0 until T1 = 9, then +1/year after

* ELASTICITIES (these are revised in 'CPM_carbon_price_module.do' 
*								  if CarbonPrice changes, i.e. if cap/trade)
gen ElasBAU_Elec = $ElecElasCoeff_b + ///
				   $ElecElasCoeff_c * ln(Spline_T1 + 1) + ///
				 2*$ElecElasCoeff_d * ln(ECoCO2Util) * ln(Spline_T1 + 1) + ///
				 2*$ElecElasCoeff_e * ln(ECoCO2Util) * ln(Spline_T2 + 1)
gen ElasPolicy_Elec = $ElecElasCoeff_b + ///
					  $ElecElasCoeff_c * ln(Spline_T1 + 1) + ///
					2*$ElecElasCoeff_d * ln(ECoCO2Util + CarbonPrice) * ln(Spline_T1 + 1) + ///
					2*$ElecElasCoeff_e * ln(ECoCO2Util + CarbonPrice) * ln(Spline_T2 + 1)

gen ElasBAU_Transp = $TranspElasCoeff_b + ///
				   2*$TranspElasCoeff_c * ln(ECoCO2Transp) * ln(Spline_T1 + 1) + ///
					 $TranspElasCoeff_d * ln(Spline_T2 + 1)
gen ElasPolicy_Transp = $TranspElasCoeff_b + ///
					  2*$TranspElasCoeff_c * ln(ECoCO2Transp + CarbonPrice) * ln(Spline_T1 + 1) + ///
						$TranspElasCoeff_d * ln(Spline_T2 + 1)

gen ElasBAU_Comp = $CompElasCoeff_b + ///
					$CompElasCoeff_c * ln(Spline_T1 + 1) + ///
				  2*$CompElasCoeff_d * ln(ECoCO2Comp) * ln(Spline_T1 + 1) + ///
				  2*$CompElasCoeff_e * ln(ECoCO2Comp) * ln(Spline_T2 + 1)
gen ElasPolicy_Comp = $CompElasCoeff_b + ///
					   $CompElasCoeff_c * ln(Spline_T1 + 1) + ///
					 2*$CompElasCoeff_d * ln(ECoCO2Comp + CarbonPrice) * ln(Spline_T1 + 1) + ///
					 2*$CompElasCoeff_e * ln(ECoCO2Comp + CarbonPrice) * ln(Spline_T2 + 1)

egen ElastElec = rowmean(ElasBAU_Elec ElasPolicy_Elec)
egen ElastTrans = rowmean(ElasBAU_Transp ElasPolicy_Transp)
egen ElastComp = rowmean(ElasBAU_Comp ElasPolicy_Comp)
gen ElastAll = ln((CO2Electricity_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Util)^ElastElec - 1) + ///
					   CO2Transport_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Transp)^ElastTrans - 1) + ///
					   CO2Comp_HybridBL * ((1 + (CarbonPrice + 0.00001) / ECoCO2Comp)^ElastComp - 1)) / ///
					   EnergyCO2Emissions_HybridBL + 1) / ln(1 + (CarbonPrice + 0.00001) / ECoCO2)
* 					   Adding " + 0.00001" to CarbonPrice to prevent ln(0)

local elastList ElastElec ElastTrans ElastComp ElastAll

foreach elas of local elastList {
	replace `elas' = 0 if Spline_T1 == 0
}


*---------------------------------------------------------------------------------------------------------
* 		Apply correction to LDC (Local Dist'n Co's) elasticities (after Dallas Burtraw, RFF) for 2012-2029
*---------------------------------------------------------------------------------------------------------

gen LDCMult = 1  									/* correction applies to 18 years (=2029-2012+1) ending 2029 */							
	replace LDCMult = $LDCcorrex if Year < 2030		// ~15% elasticity reduction for lower LDC (Local Distribution Co.) response through 2030.  

replace ElastAll = ElastAll * LDCMult  	
replace ElastElec = ElastElec * LDCMult				// LDC correction does not affect Transport, Other sectors 


/*
Note on ElastAll formula: 
(Elasticity_Overall) = ln(ratio, new-to-old CO2 emissions) / ln(ratio, new-to-old cost of carbon). 

So
(ElastAll) * ln(ratio, new-to-old cost of carbon) = ln(ratio, new-to-old CO2 emissions)
Exponentiating:
(new-to-old cost of carbon ratio)^(ElastAll) = (new-to-old CO2 emissions ratio)
Example:
if ElastAll = -1.1 and new-to-old cost of carbon ratio = 1.1, then 
	new-to-old CO2 emissions ratio = 0.9, a 10% decrease in emissions.

Element by element: 
(1 + CarbonPrice / ECoCO2_[sector]) = % increase in embedded cost of carbon due to policy
									= (ECoCO2_[sector] + Carbon Price)/ECoCO2_[sector]
									= "% Carbon Price Increase"
"% Carbon Price Increase"^(Elast[Sector]) = "emissions ratio", or (CO2_BAU - delta_CO2)/CO2_BAU for that sector
"emissions ratio" - 1) 					  = "% change, CO2[Sector]" < 0
CO2[Sector]_BAU * "% change, CO2[Sector]" = change in emissions for that sector, in MMT
SO:
Formula sums MMT changes in CO2 emissions for each sector, then 
		divides by total CO2 emissions, giving "% change total CO2 emissions". 
Then "% change total CO2 emissions" + 1, or "EnergyCO2Emissions_HybridBL + 1)" 
		gives "total emissions ratio" = (total(CO2_BAU) - total(delta_CO2))/total(CO2_BAU)
AND in final denominator:
(1 + CarbonPrice / ECoCO2) = overall ratio, new-to-old cost of carbon due to policy.
*/
