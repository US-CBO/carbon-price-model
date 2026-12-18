# Model parameters

All parameters are set in `model/set_parameters.do`, which is the only file that must be edited to change the modeled policy. Review its values before every run. The file contains four groups of parameters:

**1. Policy switches.** The main policy switches are `CarbonTax`, `Discount`, `PolicyRun`, and `CapTrade`. The first specifies a tax rate in dollars per metric ton of emissions, the second the real rate of increase in that tax rate, and the third provides a unique name to the three primary output files. The fourth switch, `CapTrade`, allows users to switch between a carbon tax and a cap-and-trade policy. These switches are accompanied by a dozen-and-a-half other, less frequently changed policy switches.

**2. Effective tax rates** (`ETRcoal`, `ETRng`, `ETRoil`). These parameters are used in calculating an effective carbon price for the case where firms’ carbon policy costs are deductible from their income tax liabilities. (Setting `AfterTaxCPrice` = 1 operationalizes this case.) The parameter values can vary by fuel type. The model uses them to compute effective carbon prices for electricity, transportation, and a composite sector, given differences in their mix of energy sources. The illustrative parameter values for this code release are calculated using the latest public IRS SOI data (Table 5.1). To use these parameters, adjust their values to reflect details of the policy affecting deductibility, and of the tax code.

**3. Cap-and-trade parameters.** These include the planning horizon, the banked-allowance goal, limits on domestic and international offsets, the rules for providing additional international offsets, assumptions about international (rest-of-world) offset demand, and starting values and bounds for the allowance-price search. (These parameters have no effect if the policy run is for a carbon tax.) All parameters are documented in `set_parameters.do`. Adjust their values to reflect proposed or simulated cap-and-trade legislation.

**4. CO2 elasticity coefficients.** These coefficients, from spline regressions fitted to EMF 2018 estimates, determine how energy-related emissions of CO2 from the electricity, transportation, and composite sector respond to price. They come from CBO Working Paper 2021-16 and should not be changed unless the elasticities are re-estimated.

## Excluding gasoline

When `ExcludeGasoline` = 1, the model estimates a policy that exempts gasoline from a carbon tax or an emissions cap. This switch overwrites coverage percentages for energy-related CO2 from the electricity, transportation, and composite sectors as well as for total GHG emissions with year-specific values coded into `set_parameters.do` (the code currently provides values for 2027 through 2036).
