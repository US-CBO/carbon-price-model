*-------------------------------------------------------------------------------
* Set parameters
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

* FOUR SETS OF PARAMETERS: 
* 		Policy Switches
* 		Effective Tax Rates
* 		Policy Switches (Cap and Trade)
*		CO2 Elasticity Coeffs

*-------------------------------------------------------------------------------
* 		Policy Switches - see 'ADDITIONAL INSTRUCTIONS' below
*-------------------------------------------------------------------------------
global PolicyRun = "2026Tax15Incr8"		// SPECIFIY A UNIQUE OUTPUT FILENAME OR YOU WILL OVERWRITE A PREVIOUS RESULT!
										//	 e.g. name of bill, BudgetOpt_[year], or specific policy 
global CapTrade = 0	   					// 0 if carbon tax, 1 if cap and trade (model solves for allowance price)
global CarbonTax = 15					// $ per ton CO2 in initial policy year 				
global Discount = 0.08					// real rate of increase in policy price (e.g. 0.01 = 1%)
global ExcludeGasoline = 0				// 0 for no, 1 for yes (exclude from carbon tax, for a Budget Option scenario)
global RealForYear = 2026	 			// GDP index normalized to this year
global StartYr = 2027					// First year carbon tax or allowance price is imposed. STARTYR MUST BE greater than FIRST YEAR IN INPUT DATA SET.	
global PAnnounceYr = 2026				// policy announcement year, determines whether SR & LR elasticities used
global AEmissFrstTax = 2027				// First year fugitive ("associated") emissions are taxed
global PriceSigLag = 0					// lag (months) in policy response for transport CO2 emissions. (See longer note below.)
global CFeeUnits = 1	  				// 1 metric, 2 short tons		
global TaxRounding = 0  				// 0 none, 1 simple, 2 compound	(see notes later in this code)
global RoundUnits = 1   				// 0 cent, 1 dollar 	    
global LDCcorrex = 1.00					// correction for Local Distribution Co's having smaller price elasticities than other utilities
global Sector = 1						// Sector = 1: reductions occur on sector basis, and total is a sum. 
										// Sector = 0: leave total CO2 emissions as is.
global AfterTaxCPrice = 1 				// 0 no, 1 yes	
global WeakFugCH4Incents = 0 			// 0 no, 1 yes
global TaxPctFLgas = 1					// percentage (in [0,1]) of tax rate applicable to FL gases, if taxed.
global IndTaxAssocCH4 = 0 				// 0 (DO NOT SET TO 1 unless 'pct coverage' code added to get_percent_coverages.do. See note there.)
global IndTaxAssocCO2 = 0 				// 0 (DO NOT SET TO 1 unless 'pct coverage' code added to get_percent_coverages.do. See note there.)
global CoverFugitives = 0				// 0 no, 1 yes
global CoverFLgases = 0					// 0 no, 1 yes


* define conditional replacement values for three parms
if $ExcludeGasoline == 1 {
	replace GHGTotal_PctCovered = 0.611928043544191 if Year == 2027 
	replace co2Energy_PctCovered = 0.778451838879159 if Year == 2027 
	replace co2Trans_PctCovered = 0.434312552418228 if Year == 2027 

	replace GHGTotal_PctCovered = 0.612749189931204 if Year == 2028 
	replace co2Energy_PctCovered = 0.779578021015762 if Year == 2028 
	replace co2Trans_PctCovered = 0.437188929270338 if Year == 2028

	replace GHGTotal_PctCovered = 0.613570336318217 if Year == 2029 
	replace co2Energy_PctCovered = 0.780704203152364 if Year == 2029 
	replace co2Trans_PctCovered = 0.440065306122449 if Year == 2029 

	replace GHGTotal_PctCovered = 0.614665198167568 if Year == 2030 
	replace co2Energy_PctCovered = 0.782205779334501 if Year == 2030 
	replace co2Trans_PctCovered = 0.443900475258597 if Year == 2030 

	replace GHGTotal_PctCovered = 0.615760060016920	if Year == 2031 
	replace co2Energy_PctCovered = 0.783707355516637 if Year == 2031 
	replace co2Trans_PctCovered = 0.447735644394744 if Year == 2031 

	replace GHGTotal_PctCovered = 0.616307490941595	if Year == 2032 
	replace co2Energy_PctCovered = 0.784458143607706 if Year == 2032 
	replace co2Trans_PctCovered = 0.449653228962818 if Year == 2032 

	replace GHGTotal_PctCovered = 0.617402352790946 if Year == 2033 
	replace co2Energy_PctCovered = 0.785959719789842 if Year == 2033 
	replace co2Trans_PctCovered = 0.453488398098966 if Year == 2033 

	replace GHGTotal_PctCovered = 0.618223499177960 if Year == 2034 
	replace co2Energy_PctCovered = 0.787085901926445 if Year == 2034 
	replace co2Trans_PctCovered = 0.456364774951076 if Year == 2034 

	replace GHGTotal_PctCovered = 0.619044645564973 if Year == 2035 
	replace co2Energy_PctCovered = 0.788212084063047 if Year == 2035 
	replace co2Trans_PctCovered = 0.459241151803187 if Year == 2035 

	replace GHGTotal_PctCovered = 0.619865791951986 if Year == 2036 
	replace co2Energy_PctCovered = 0.789338266199650 if Year == 2036 
	replace co2Trans_PctCovered = 0.462117528655298 if Year == 2036
	}
	

/* ADDITIONAL INSTRUCTIONS for policy switches
Discount: 					Real rate at which allow price or carbon tax rise in expectation. Value is based on specifics of bill. Model documentation provides
								rationale for different values. 5.6% assumes allowances as risky as economy as whole, should rise at rate reflecting risk to economy
RealForYear: ...........	Normalizes GDP index to this year (e.g. if 2020, new_GDP = (GDPindex for 20xx)/(GDPindex for 2020)), with xx within data range, e.g in (2018-2060)
PriceSigLag: 				Lag (in months) in refined product sector's response to carbon price (as specified in legislation). See Model Documentation for more detailed description.
							If StartYr is the same as the first year in the input data, PriceSigLag does not affect CO2 in the first policy year
CFeeUnits: 					=1 if $ per METRIC ton; =2 if $ per SHORT ton. (If '2', model divides C prices (taxes) by 0.907185 for short vs metric ton tax.
								This parameter applies only to carbon tax. (For cap/trade, units are embedded in # of allowances, which are an external input).
RoundUnits: 				=0 to round up to next cent, =1 to round up to next dollar. 	
								Both rounding scalars: How future tax rates to be set (as set forth in legisl) when a function of a price index
LDCcorrex:	............	=1.00 for 0% correction; =0.9531593 for 5.4% correction; =0.8807202 for 15% 
								LDC (Local Distribution Co.) correction for reduced elasticity at, e.g., independent muni-owned utility.
Sector:						=1: data include (or =0 (rare) do NOT include) sector-specific emiss reductions (and model uses them). 
AfterTaxCPrice: ........	=1 to REDUCE (or =0 to NOT) carbon price by fuel-specific "Effective Tax Rates".
								If =1, P' = P*(1-ETR), where ETR is calculated for coal, oil and gas using public IRS SOI data.
WeakFugCH4Incents: .....	=1 to reduce (or =0 to NOT) elasticities "PctReduxCHCoalmine" and "PctReduxCHNatGas" by 50%.
TaxPctFLgas: ...........	Percent of carbon tax rate that applies to fluorinated gases, if they are to be taxed at all. (If not taxed, this scalar has no effect.)
								Default: 100% of tax rate applies ($TaxPctFLgas=1). If rate is stepped up over time (e.g. Whitehouse), GEN A STATA VAR w/year-specific rates for FL gases. 
IndTaxAssocCH4: 			=1 if associated CH4 (from coal mining, oil prodn-transp-storage) treated as indirectly taxed (adjusts tax so effect is 'as if' assoc CH4 taxed directly)
IndTaxAssocCO2: 			=1 if associated CO2 to be treated as indirectly taxed (as in Whitehouse (2019)).
CoverFugitives:				=1 if fugitive CO2 and CH4 are to be directly taxed (see 'adjust_pct_coverages.do').
CoverFLgases:				=1 if fluorinated gases are to be directly taxed (see 'adjust_pct_coverages.do').   */

					
*-------------------------------------------------------------------------------
* 	 Effective Tax Rates (calculated from public IRS SOI data, Table 5.1)
*-------------------------------------------------------------------------------
global ETRcoal = 0.198		// These fuel-source ETRs are calculated as (Income subject to tax)/(Total income after credits)
global ETRng = 0.189		// ...for "coal mining" and "oil and gas extraction", resp., from the most recent year(s)
global ETRoil = 0.189		// ...for which uncensored data available. They are applied as CarbonPrice*(1-ETR*$AfterTaxCPrice)


*-------------------------------------------------------------------------------
* 		CAP AND TRADE policy switches - (no effect if policy is carbon tax) 
*-------------------------------------------------------------------------------
global PlanningHorizon = 28					// Policy years, or ($StartYr to final year of policy, inclusive). (E.g.: =28 <==> 2027 through 2054)
*	global FinalBankingYr=2054				// Specify EITHER FinalBankingYr *OR* Planning Horizon. Neither is invoked after defining PolicyTargetYr 
	global PolicyTargetYr = $StartYr + $PlanningHorizon - 1	// =2054 if P.H. = 28 and $StartYr=2027 (so goal allowances must be generated by 2054). 
*	global PolicyTargetYr=FinalBankingYr 			// =2054 if FinalBankingYr = 2054      (so goal allowances must be generated by 2054). 
global BankGoal = 1000 						// Number of Allowances Banked at last year of horizon //
											// Banked emissions allowances target in PolicyTargetYr, achieved via CarbonPrice solver (below) if CapTrade=1.  
global HFCoffsets = 1 						// =1: Turn ON HFC Model, which operates like carbon price model except w/no HFC offsets. 0=Turn OFF HFC model
global IntlDelay = 0						// Years after StartYr when new intercept terms (see IntlForest6, IntlNonForest6) are swapped into Int'l Offsets prediction eqns  									 
												/* This parameter adjusts intercepts 'IntlForest6' and 'IntlNonForest6' */
global MaxDomOffsets = 1500					// Policy cap on Domestic Offsets (millions)
global MaxIntlOffsets = 500					// Policy cap on International Offsets (millions)
global TriggerForMoreIntl = 1500			// Policy trigger on Domestic Offsets BELOW WHICH (if also below $MaxDomOffsets) addl Intl Offsets made available to emitters 
global AddIntlBelowTrigger = 500			// Policy cap on Additional Intl Offsets made available if Domestic Offsets are below $MaxDomOffsets 
global IntlOffConvFactor = 1.25				// CarbonPrice deflator for use in regression equations predicting Intl Offsets ("Int'l Offset ratio 1.25 to 1 after 2018") 
global FirstYr_IntlOffConv = 2028			// First year in which $Factor_IntlOffConv CarbonPrice deflator is applied 
global MaxAgSequest = 1758					// 1758 reflects 2030 US sequestration potential @ CO2 price of $50/MMT 
												// 	 See Table A-1 of CBO report, "Potential for Carbon Sequestration in the U.S." (2007).
*Int'l Forestry, non-forestry				// Next FOUR parameters account for EPA's having ignored intl demand when estimating intl offset supply
global IntlForestMaxEPA = 0.2				// International Forestry Offsets: Max % of EPA Estimate by 2050
global IntlForestFirstYr = 0.1				// International Forestry Offsets, First Year % EPA #'s
global IntlNonForestMaxEPA = 0.6			// International Non-Forestry Offsets, Max % EPA #'s by 2050 
global IntlNonForestFirstYr = 0.15			// International Non-Forestry Offsets, First Yr % EPA #'s 

global MaxROWOffsetDemand = 2456			// Max Demand for Offsets outside the US, for Modeling (enter 0 if fixed maximum NOT desired)
global PctOffsetsToROW = 0.66				// Percent of Int'l Offsets Allocated to NON-US emitters, for Modeling (enter 0.00 if ALL Intl offsets assumed available to US) 
*Upper, lower bounds for price-search algorithm
* Values can hasten search for solution (when carbon price achieves banked allowance goal for policy end year)
global LPw = 5  							// lower bound allowance price in policy year 1 ('w' indicates search variable (w = "walk")
global UPw = 45  							// upper bound allowance price in policy year 1
global CPw = 5  							// current value allowance price in policy year 1
global LBw = 0  							// lower bound banked allowances for policy end year
global UBw = 0  							// upper bound banked allowances for policy end year
global CBw = 0  							// current value banked allowances for policy end year
*Developer switch
global ReplaceNRG = 0						// 0 = Leave UnPriced_NRGCO2 as EnergyCO2Emissions_NotCovered*(1 - (1 + CarbonPrice/ECoCO2)^ElastAll) in CPM_carbon_price_module. 
											// 1 = Overwrite with sum(Unpriced_elecCO2 Unpriced_transpCO2 Unpriced_compCO2).  
											//     		DO NOT set to 1 unless doing sector-level analysis with non-zero values assigned to those unpriced sector vars in CPM module.



*-------------------------------------------------------------------------------
* 	CO2 ELASTICITY Coefficients (from fitted spline regressions)
*-------------------------------------------------------------------------------
global ElecElasCoeff_b   = -0.7228854
global ElecElasCoeff_c   =  1.161952
global ElecElasCoeff_d   = -0.2169173
global ElecElasCoeff_e   =  0.0092352
global TranspElasCoeff_b = -0.2980034
global TranspElasCoeff_c = -0.0010243
global TranspElasCoeff_d = -0.0014528
global CompElasCoeff_b   = -0.1558319
global CompElasCoeff_c   =  0.0950861
global CompElasCoeff_d   = -0.018075
global CompElasCoeff_e   =  0.0009574
*	See CBO Working Paper 2021-16, "How CO2 Emissions Would Respond to a Tax or 
* 									Allowance Price: An Update" by Ron Gecan		
