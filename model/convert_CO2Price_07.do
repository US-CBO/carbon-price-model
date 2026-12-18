*-------------------------------------------------------------------------------
* Convert CO2 price 07
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

*	Express carbon price in $2007 for use with pseudo-elasticity coeffs
quietly summarize GDPDeflator if Year == $RealForYear, meanonly
scalar GDPdeflate_RFY = r(mean)								

quietly summarize GDPDeflator_07
scalar GDPdeflate_07 = r(max)
 								
global Convert07 = GDPdeflate_07 / GDPdeflate_RFY
