*-------------------------------------------------------------------------------
* Calculate carbon tax
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


// WARNING: Data must include at least one year prior to StartYr or 
//			initial CPIratio and tax rate for year 2 cannot be calculated 

gen CTax = ${CarbonTax}										// Initialize with first-year value
replace CTax = 0 if Year < $StartYr

gen CPIratio = CPIindex[_n-1] / CPIindex[_n-2]				// Adjust current tax rate using the CPI delta between the two most recent years
replace CPIratio = 1 if (Year < ( $StartYr+1 ) | (_n < 3))

gen CPIratprod = 1											// Cumulative product of CPIratios, to simplify tax-rate expression
replace CPIratprod = CPIratprod[_n-1] * CPIratio in 2/L 	// Value will be '1' until (StartYr+1))

gen DiscYr = (Year - ${StartYr})							// Exponent term in the future-discounting expression.
replace DiscYr = 0 if DiscYr < 0						


* Future-year carbon tax rates are based on product of CPI ratios, inflated by Discount
*			   (a social discount rate), and rounded as called for in legislation
replace CTax = (CTax * (1 + ${Discount})^(DiscYr) * CPIratprod * ($TaxRounding == 0) + 	   		/*no rounding*/ 		///
				ceil(CTax * (1 + ${Discount})^(DiscYr) * CPIratprod) * 											   		///
							($TaxRounding > 0) * ($RoundUnits == 1) +  			/*simple rounding to next dollar*/ 		///
			   (ceil(100 * CTax * (1 + ${Discount})^(DiscYr) * CPIratprod)/100) * 								   		///
							($TaxRounding > 0) * ($RoundUnits == 0))    		/*simple rounding to next cent*/

replace CTax = (ceil(CTax[_n-1] * (1 + ${Discount}) * CPIratio) * 												   		///
							($TaxRounding == 2) * ($RoundUnits == 1) + 			/*compound rounding to next dollar*/	///
		       (ceil(100 * CTax[_n-1] * (1 + ${Discount}) * CPIratio)/100) * 							 				///
							($TaxRounding == 2) * ($RoundUnits == 0)) 	 		/*compound rounding to next cent*/		///
						 if ($TaxRounding == 2 & DiscYr>0) 

				
* Adjust for short-ton vs. metric-ton units
replace CTax = CTax/(1 * ($CFeeUnits == 1)/*mt*/ + 0.907185 * ($CFeeUnits == 2)/*st*/ + ///
					 0*($CFeeUnits < 1 | $CFeeUnits > 2) /*error trap*/)

* Adjust for 'associated emissions' treated as indirectly taxed and convert into real $RealForYear dollars. 
replace CTax = (AEFA * CTax / GDPDeflator) * GDPDeflator[$RealYrObsNum]
