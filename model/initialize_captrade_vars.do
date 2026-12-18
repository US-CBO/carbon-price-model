*-------------------------------------------------------------------------------
* Initialize cap-and-trade variables
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


* BANKED ALLOWANCES (annual and cumulative)
gen bank = 0
gen CumulativeBank = 0

* EMISSIONS OFFSETS variables for cap and trade policies.
gen AgSequest = 0
gen IntlForestOffsets = 0
gen IntlNonForestOffsets = 0
gen ROWOffDemand = 0
gen DomOffAvail = 0
gen AdjMaxIntlOffsets = 0  			// To avoid Stata name confusion with MaxIntlOffsets, 'Adj' MUST be used as prefix, NOT as suffix. 
gen IntlOffAvail = 0
gen TotOffAvail = 0

gen OffsetsAvail=0
	replace OffsetsAvail = 1 if Year >= $StartYr	

* Conversion factor for carbon price sensitivity of offsets (e.g. 1.25 for year > $FirstYr_IntlOffConv)
gen IntlOffConv=1
	replace IntlOffConv = $IntlOffConvFactor if (Year >= $FirstYr_IntlOffConv)

*-------------------------------------------------------------------------------
* Calculate intercept shifters. 
*-------------------------------------------------------------------------------
gen IntlForestMult=0
	replace IntlForestMult = $IntlForestFirstYr + (Year - $StartYr - $IntlDelay) * ///		
		($IntlForestMaxEPA - $IntlForestFirstYr) / ($PolicyTargetYr - $StartYr - $IntlDelay) ///
				if Year >= ($StartYr + $IntlDelay)
	replace IntlForestMult = $IntlForestMaxEPA if Year > $PolicyTargetYr

gen IntlNonForestMult=0
	replace IntlNonForestMult = $IntlNonForestFirstYr + (Year - $StartYr - $IntlDelay) * ///
		($IntlNonForestMaxEPA - $IntlNonForestFirstYr) / ($PolicyTargetYr - $StartYr - $IntlDelay) ///
				if Year >= ($StartYr + $IntlDelay)
	replace IntlNonForestMult = $IntlNonForestMaxEPA if Year > $PolicyTargetYr
* For explanations of Mult terms, see CARBON_REVENUE_MODULE.do 
*					where IntlForestOffsets, IntlNonForestOffsets are replaced.

* Allowances ("net of off-the-top") to be sold each year, as (Total - Reserve).
gen Cap = Allowances - StratReserve
