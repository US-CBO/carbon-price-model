*-------------------------------------------------------------------------------
* Initialize price responses
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

* PRICED EMISSIONS: levels of emissions under (tax or cap) policy scenario
* Although the gases in 'foreach gas' include aggregate variables NOT in the _Covered, _NonCovered mata matrices,
*			the list of gases in those 'foreach' loops MUST BE IN SAME SORT ORDER as they appear in those matrices (see comment block at bottom).
*			Exception: hiGWP appears (just before gwpHFC) in Priced_ and UnPriced_ but not in _Covered or _NonCovered. 
* The two 'foreach' loops MUST NOT BE COMBINED, else the Priced_, UnPriced_ vars would be interleaved (incorrect list order).
foreach gas in totGHG NRGCO2 elecCO2 transpCO2 compCO2 othGHG agCO2 otherNECO2 CH4 CH4landfill ///
		CH4coal CH4NGoil CH4stnmobl CH4landuse CH4Ag CH4other N2O N2OAg N2Ostnmobl N2Oadipic N2Olanduse N2Oother ///
		hiGWP gwpHFC gwpPFC gwpSF6 gwpNF3 { 
  gen Priced_`gas' = 0					// Covered emissions under policy scenario
  }
foreach gas in totGHG NRGCO2 elecCO2 transpCO2 compCO2 othGHG agCO2 otherNECO2 CH4 CH4landfill ///
		CH4coal CH4NGoil CH4stnmobl CH4landuse CH4Ag CH4other N2O N2OAg N2Ostnmobl N2Oadipic N2Olanduse N2Oother ///
		hiGWP gwpHFC gwpPFC gwpSF6 gwpNF3 { 
  gen UnPriced_`gas' = 0  				// Uncovered emissions under policy scenario
  }									// Reductions in uc emissions generate allowances sold to emitters of covered emissions
  

* Initialize the PRICE-RESPONSE variables (pseudo-elasticities) for non-CO2 GHG emissions
* These will receive new values in CPM module
gen PctReduxCHLandfill = 0
gen PctReduxCHCoalmine = 0		 
gen PctReduxCHNatGas = 0
gen PctReduxNOAdipic = 0			 
gen PctReduxCHAgForest = 0		 
gen PctReduxHFCs = 0				 
gen PctReduxPFCs = 0
