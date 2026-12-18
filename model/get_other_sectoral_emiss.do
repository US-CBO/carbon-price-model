*-------------------------------------------------------------------------------
* Get other sectoral emissions
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do


* Calculate 'Other' Sector CO2e emissions as function of Sectoral emissions
* 	No need to hybridize these vars because they are entirely EIA projections
* 	DO NOT RE-ORDER: calculations further down depend on those above.	

* Exclude pipeline NatGas from transport emissions. Count only CNG-LG.
replace CO2e_TranspoNatGas = CO2e_TranspoNatGas * EnrgConsTransp_CNGLNG / ///
							(EnrgConsTransp_CNGLNG + EnrgConsTrans_PipelnDistnFuelNG)

* Calculate CO2 emissions for 'Other' sector, as Total net of Electric, Transport emissions.
gen CO2e_OtherPetroleum = CO2_Petroleum - CO2e_ElecPowerPetroleum - CO2e_TranspoPetroleum
gen CO2e_OtherNatGas = CO2_NatGas - CO2e_ElecPowerNatGas - CO2e_TranspoNatGas
gen CO2e_OtherCoal = CO2_Coal - CO2e_ElecPowerCoal

gen CO2e_TotalOther = CO2e_OtherPetroleum + CO2e_OtherNatGas + CO2e_OtherCoal

gen OilShrCO2e_Other = CO2e_OtherPetroleum/CO2e_TotalOther
gen NGShrCO2e_Other = CO2e_OtherNatGas/CO2e_TotalOther
gen CoalShrCO2e_Other = CO2e_OtherCoal/CO2e_TotalOther
