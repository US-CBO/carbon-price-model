*-------------------------------------------------------------------------------
* Calculate ETRs
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do
													

* 	Calculate effective tax rates (ETRs) on energy use, by sector

* 	NOTE - 5-year moving averages after 2035 due to data unavailability
gen ETRelec = (Year<2036) * ///
	($ETRcoal * CO2e_ElecPowerCoal + ///
	 $ETRng * CO2e_ElecPowerNatGas + ///
	 $ETRoil * CO2e_ElecPowerPetroleum) / ///
	(CO2e_ElecPowerCoal + CO2e_ElecPowerNatGas + CO2e_ElecPowerPetroleum)
											
gen ETRtrans= (Year<2036) * ///
	($ETRng * CO2e_TranspoNatGas + $ETRoil * CO2e_TranspoPetroleum) / ///
			  (CO2e_TranspoNatGas + CO2e_TranspoPetroleum)

gen ETRothr = (Year<2036) * ///
	($ETRcoal * CO2e_OtherCoal + ///
	 $ETRng * CO2e_OtherNatGas + ///
	 $ETRoil * CO2e_OtherPetroleum) / ///
	(CO2e_OtherCoal + CO2e_OtherNatGas + CO2e_OtherPetroleum)

replace ETRelec = (ETRelec[_n-1] + ETRelec[_n-2] + ETRelec[_n-3] + ///
					ETRelec[_n-4] + ETRelec[_n-5]) / 5 if (Year>=2036)

replace ETRtrans = (ETRtrans[_n-1] + ETRtrans[_n-2] + ETRtrans[_n-3] + ///
					 ETRtrans[_n-4] + ETRtrans[_n-5]) / 5 if (Year>=2036)

replace ETRothr = (ETRothr[_n-1] + ETRothr[_n-2] + ETRothr[_n-3] + ///
					ETRothr[_n-4] + ETRothr[_n-5]) / 5 if (Year>=2036)
* NOTE - Despite its name, ETRothr is applied to both CO2Comp and CO2NonEnergy 
*				(latter split into CO2Ag and CO2Other = Co2NonEnergy - CO2Ag)
 
