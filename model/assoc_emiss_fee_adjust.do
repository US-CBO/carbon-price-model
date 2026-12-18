*-------------------------------------------------------------------------------
* Assoc emiss fee adjust
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


*-------------------------------------------------------------------------------
* CALCULATE Associated Emissions Fee Adjustment (AEFA) factor
*-------------------------------------------------------------------------------

/* NOTE: 
	This module is maintained as an example showing that CPM must sometimes be adapted
	to reflect specific legislative provisions. Here, AEFA was developed for past proposed 
	legislation that would have caused carbon tax rates to be adjusted so that total revenues 
	would be (approximately) the same AS IF fugitive emissions of CO2 and/or CH4 **were 
	directly taxed** even though the proposed carbon tax WOULD NOT ACTUALLY TAX those emissions. 
	Any future legislation implementing such an adjustment (or similar) would require CPM users 
	to write new code here reflecting the specifics of that legislation.
	This may also require making some revisions in get_percent_coverages.do.
*/
	
	

* 	AEFA reflects % change in covered emissions if associated/fugitive emissions are to be treated as "covered".
gen AEFA = 1*(Year < $AEmissFrstTax) + (Year >= $AEmissFrstTax ) * ((TotGHGEmiss_Covered + ///
			 ($IndTaxAssocCH4 * CH4AssocEmiss_HybridBL + $IndTaxAssocCO2 * CO2AssocEmiss_HybridBL)) / ///
			 (TotGHGEmiss_Covered + 1*(TotGHGEmiss_Covered == 0)))

/* 	How AEFA works: 
 		Fugitive emissions of CH4 and CO2 can affect the tax individually or in combination,
			CH4 from production of crude oil, coal, or natural gas, CO2 just from natural gas.
		The 0-1 values of the 'IndTaxAssoc' variables indicate whether either type of fugitive is to be taxed.
 		Until the first year the tax applies, AEFA = 1.
		After that, the AEFA numerator adds fugitive emissions totals 'CH4AssocEmiss_HybridBL' 
		and/or 'CO2AssocEmiss_HybridBL' to total covered GHG emissions.
		AEFA is ratio of augmented total to original total TotGHGEmiss_Covered. 
		The "1*(TotGHGEmiss_Covered==0)" term prevents div by zero in pre-policy years.
*/

/* Notes: IndTaxAssoc scalars reflect Whitehouse (2019) effort to, in effect, tax fugitives 
		   via the equivalent tax on base emissions ("in effect" because fugitives not 
		   directly observable). Setting either or both IndTaxAssoc scalars to 1 causes 
		   legislated carbon tax to be grossed up by AEFA factor. 
 		 Applying that grossed-up tax to BAU emissions should approximately yield 
		   same tax revenue as if original (i.e. legislatively specified) tax rate
		   were applied to ALL emissions (direct + fugitives).
*/
