*-------------------------------------------------------------------------------
* Calculate emberdded cost of CO2
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


* BASELINE CO2 PRICES, aka ECoCO2 (embedded costs of carbon).



*   First, create global variables needed for converting from $AEO dollars to $RealForYear dollars
* 		IDENTIFY row number for year = RealForYear
gen dummy = (_n)*(Year == $RealForYear)
quietly summarize dummy
global RealYrObsNum = r(max)		// For use in converting carbon fee to real dollars for year 'RealForYear'
drop dummy
*		IDENTIFY row number for year = AEOPriceYear
gen dummy = (_n)*(Year == AEOPriceYear[1])
	quietly summarize dummy
	global AEOPrYrObsNum = r(max)		// For use in converting carbon fee to real dollars for year 'AEOPriceYear'
drop dummy

global ECoConvert = GDPDeflator[$RealYrObsNum] / GDPDeflator[$AEOPrYrObsNum]

* Next, some preliminary measures
* (1) Average transport fuel price, weighted by expenditure
gen WtAvgOilPrices = (EnrgPricTransp_Propane * EnrgConsTransp_Propane + EnrgPricTransp_E85 * EnrgConsTransp_E85 + ///
						EnrgPricTransp_MotrGas * EnrgConsTransp_MotrGas + EnrgPricTransp_JetFuel * EnrgConsTransp_JetFuel + ///
						EnrgPricTransp_Diesel * EnrgConsTransp_Diesel + EnrgPricTransp_ResidualFuelOil * EnrgConsTransp_ResidualFuelOil) / ///
					   (EnrgConsTransp_Propane + EnrgConsTransp_E85 + EnrgConsTransp_MotrGas + ///
						EnrgConsTransp_JetFuel + EnrgConsTransp_Diesel + EnrgConsTransp_ResidualFuelOil)

* (2) TFV variables = P*Q, by fuel type and sector (TFV = Total Final Value, or revenues excluding feedstocks (e.g. asphalt), which are not combusted)
gen TFVOil = ((AvPrice_Propane * TotEnergyCons_LiqPetrolGas + AvPrice_E85 * TotEnergyCons_E85 + ///
				AvPrice_MotrGas * TotEnergyCons_MotrGas + AvPrice_JetFuel * TotEnergyCons_JetFuel + ///
				AvPrice_DistFuelOil * TotNonUtilEnergyCons_DistFuelOil + ///
				AvPrice_ResidualFuelOil * TotNonUtilEnrgyCons_ResidFuelOil) / ///
			(TotEnergyCons_LiqPetrolGas + TotEnergyCons_E85 + TotEnergyCons_MotrGas + ///
			 TotEnergyCons_JetFuel + TotNonUtilEnergyCons_DistFuelOil + TotNonUtilEnrgyCons_ResidFuelOil)) * ///
			(DelivPetrolNonUtil_Quads + Petrol_Utilities) - ((ElecPwr_DistFuelOil * TotUtilEnergyCons_DistFuelOil + ///
			 ElecPwr_ResidualFuelOil * TotUtilEnrgyCons_ResidualFuelOil) / (TotUtilEnergyCons_DistFuelOil + ///
			 TotUtilEnrgyCons_ResidualFuelOil)) * Petrol_Utilities - ((Indus_Propane * Qty_LiqPetrolGasFeedstocks + ///
			 EnergyPric_PetrochemFeedstocks * Qty_PetrochemFeedstocks + EnergyPric_AsphaltRoadOil * Qty_AsphaltRoadOil) / ///
			(Qty_LiqPetrolGasFeedstocks + Qty_PetrochemFeedstocks * (EnergyPric_PetrochemFeedstocks != 0) + ///
			 Qty_AsphaltRoadOil)) * (Qty_LiqPetrolGasFeedstocks + Qty_PetrochemFeedstocks + Qty_AsphaltRoadOil) + ///
			 (Petrol_Utilities*Price_Electricity * (Electricity_Quads / InputsElecGen_Quads))

gen TFVNG = PriceToAll_NatGas * ((TotCons_NatGas - NatGas_Utils) + NatGas_Utils) - ///
			NatGas_Utils * PriceUtilities_NatGas - DelFeedstocks_NatGas * PriceFeedstocks_NatGas + ///
			(NatGas_Utils * Price_Electricity * (Electricity_Quads / InputsElecGen_Quads))

gen TFVCoal= ((AvPriceAll_MetallCoal * TotEnergyCons_MetallCoal + AvPriceAll_OtherCoal * TotEnergyCons_OtherCoal ///
				/* + AvPriceAll_CoalToLiq * TotEnergyCons_CoalToLiqHeatPower*/) / (TotEnergyCons_MetallCoal + ///
				TotEnergyCons_OtherCoal /* + TotEnergyCons_CoalToLiqHeatPower*/)) * (Resident_Coal + Comm_Coal + Indus_Coal + ///
				DelCoal_Utils) - PriceCoal_Utils * DelCoal_Utils + (DelCoal_Utils * ///
				Price_Electricity * (Electricity_Quads / InputsElecGen_Quads))

gen TFVOilTransp = EnrgPricTransp_Propane * EnrgConsTransp_Propane + EnrgPricTransp_E85 * ///
				   EnrgConsTransp_E85 + EnrgPricTransp_MotrGas * EnrgConsTransp_MotrGas + ///
				   EnrgPricTransp_JetFuel * EnrgConsTransp_JetFuel + EnrgPricTransp_Diesel * ///
				   EnrgConsTransp_Diesel + EnrgPricTransp_ResidualFuelOil * EnrgConsTransp_ResidualFuelOil + ///
				   (EnrgConsTransp_Hydrogen + EnrgConsTransp_OthrPetroleum) * WtAvgOilPrices

gen TFVNGTransp = EnrgPricTransp_NatGas * EnrgConsTransp_CNGLNG

gen TFVOilOther = TFVOil - Petrol_Utilities * Price_Electricity * (Electricity_Quads / InputsElecGen_Quads) - TFVOilTransp

gen TFVNGOther = TFVNG - NatGas_Utils * Price_Electricity * (Electricity_Quads / InputsElecGen_Quads) - TFVNGTransp 

gen TFVCoalOther = TFVCoal - DelCoal_Utils * Price_Electricity * (Electricity_Quads / InputsElecGen_Quads) 


*--------------------------------------------------------------------------------------------
* Calculate BASELINE CO2 PRICES in $RealForYear dollars
*	ECoCO2~ measures how much consumers value the good that emits CO2.
*		e.g. gasoline @ $4/gal, consumers implicitly paying ~$450 per ton CO2 emitted.
*		ECoCO2~ thus determines the percentage change in a good's price from a tax on carbon.
*--------------------------------------------------------------------------------------------
gen ECoCO2 = $ECoConvert / ((CO2_Petroleum / CO2_TotFossFuelCalculate) / (1000 * (TFVOil) / CO2_Petroleum) + ///
				  (CO2_NatGas / CO2_TotFossFuelCalculate) / (1000 * (TFVNG) / CO2_NatGas) + ///
				  (CO2_Coal / CO2_TotFossFuelCalculate) / (1000 * (TFVCoal) / CO2_Coal)) 

gen ECoCO2Util = $ECoConvert / ((CO2e_ElecPowerPetroleum / (CO2e_ElecPowerPetroleum + CO2e_ElecPowerNatGas + ///
				CO2e_ElecPowerCoal)) / ((1000 / CO2e_ElecPowerPetroleum) * Petrol_Utilities * ///
				Price_Electricity * (Electricity_Quads / InputsElecGen_Quads)) + ///
				(CO2e_ElecPowerNatGas / (CO2e_ElecPowerPetroleum + CO2e_ElecPowerNatGas + ///
				CO2e_ElecPowerCoal)) / ((1000 / CO2e_ElecPowerNatGas) * NatGas_Utils * ///
				Price_Electricity * (Electricity_Quads / InputsElecGen_Quads)) + ///
				(CO2e_ElecPowerCoal / (CO2e_ElecPowerPetroleum + CO2e_ElecPowerNatGas + ///
				CO2e_ElecPowerCoal)) / ((1000 / CO2e_ElecPowerCoal) * DelCoal_Utils * ///
				Price_Electricity * (Electricity_Quads / InputsElecGen_Quads)))
				 
gen ECoCO2Transp = $ECoConvert / ((CO2e_TranspoPetroleum / (CO2e_TranspoPetroleum + CO2e_TranspoNatGas)) / ///
					((1000 / CO2e_TranspoPetroleum) * TFVOilTransp) + ///
					 (CO2e_TranspoNatGas / (CO2e_TranspoPetroleum + CO2e_TranspoNatGas)) / ///
					 ((1000 / (CO2e_TranspoNatGas)) * TFVNGTransp))	
					
gen ECoCO2Comp = $ECoConvert / (OilShrCO2e_Other / (1000 * TFVOilOther / CO2e_OtherPetroleum) + NGShrCO2e_Other / ///
					  (1000 * TFVNGOther / CO2e_OtherNatGas) + CoalShrCO2e_Other / ///
					  (1000 * TFVCoalOther / CO2e_OtherCoal))


* Extend ECoCO2~ by 10 years by linear extrapolation for forward-looking cap/trade decisions.
forval year = 2051/2060 {
    replace ECoCO2 = L.ECoCO2 * (L.ECoCO2 / L11.ECoCO2)^0.1 if Year == `year' 
    replace ECoCO2Util = L.ECoCO2Util * (L.ECoCO2Util / L11.ECoCO2Util)^0.1 if Year == `year' 
    replace ECoCO2Transp = L.ECoCO2Transp * (L.ECoCO2Transp / L11.ECoCO2Transp)^0.1 if Year == `year' 
    replace ECoCO2Comp = L.ECoCO2Comp * (L.ECoCO2Comp / L11.ECoCO2Comp)^0.1 if Year == `year' 
}

keep Year GDPDeflator CPIindex realGDP ///
	ECoCO2 ECoCO2Util ECoCO2Transp ECoCO2Comp ///
	GHGTotal_PctCovered - nf3_PctCovered ///  
	CO2Electricity_HybridBL - CH4AssocEmiss_HybridBL GWPHFCs_HybridBL ///
	TotGHGEmiss_Covered - OtherGHG_Covered TotGHGEmiss_NotCovered - OtherGHG_NotCovered ///
	CO2e_ElecPowerPetroleum - CO2e_TranspoNatGas CO2e_OtherPetroleum - CO2e_TotalOther ///
	CO2_Petroleum CO2_NatGas CO2_Coal EnrgConsTrans_PipelnDistnFuelNG EnrgConsTransp_CNGLNG ///
	Allowances StratReserve AEFA
