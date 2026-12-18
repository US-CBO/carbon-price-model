cls
set more off
clear all

global ModelPath "Enter/your/full/file/path/here"
cd "$ModelPath"
*-------------------------------------------------------------------------------
* Set relative file paths
*-------------------------------------------------------------------------------
global InputsPath "..\inputs"		// This means "[your drive]:\~\Carbon Price Model\inputs"
global InputDataFile "CPM_InputData2026.csv"

global OutputsPath "..\outputs"

quietly {
do read_input_data.do			 // GHG inventory, EIA projections, % priced emiss, allowances, GDP, CPI
*	Input data must begin BEFORE StartYr

*-------------------------------------------------------------------------------
* Set parameter values for modeled legislation
*-------------------------------------------------------------------------------
do set_parameters.do			// critical task: CHECK VALUES BEFORE EACH POLICY SIM!
*								   Add switch (in this do file) for taxing ag emissions if desired

	
*---------------------
* Execute CPM modules
*---------------------
* Check that gases not covered by standard carbon tax have 0 coverage values in input file
*	Program exits if violated (excludes CH4, fluorinated gases because for them Stata CPM can recover if != 0.)
if (co2Fugitives_CheckZero + NonCTaxNonFugGases_CheckZero) != 0 {
	noisily display "Emissions not covered by carbon tax must be set to 0 in input data." 
	exit 1
	}
do get_percent_coverages.do		 // Apply policy switches, get base pct of emissions covered under policy
do get_hybrid_baselines.do		 // Apply EIA projections to GHG inventory emissions
do get_covered_emissions.do		 // Apply % priced (est'd policy coverage) to baseline emissions
do get_other_sectoral_emiss.do	 // Define 'Other' emissions as Total-Electricity-Transpo residual
do get_emissions_totals.do		 // Recalculate covered emissions for any add-on policies 
do assoc_emiss_fee_adjust.do	 // Account for fugitive emissions if covered
do calc_embedded_cost_co2.do	 // Calculate baseline cost of CO2 embedded in products
do read_pseudo_elasticities.do	 // Read price responses for N2O, CH4, HFCs, PFCs, SFCs, Int'l
do calculate_ETRs.do			 // Calculate sectoral effective tax rates on energy use
do initialize_captrade_vars.do		
do initialize_price_responses.do // PctRedux (for non-CO2 GHGs) and the like 
do calculate_carbon_tax.do		 // f(start value, future CPI, social disc rate, method of rounding)
do calculate_elasticities.do	 // CO2 price arc-elasticities as f(estimated slope parms)
do convert_CO2Price_07.do		 // Convert carbon price to $2007 for use with pseudo-elasticities
}

do CPM_carbon_price_module.do	 // Apply carbon price to emissions

quietly do save_model_outputs.do
