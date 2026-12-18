*-------------------------------------------------------------------------------
* Save model outputs
*-------------------------------------------------------------------------------
* Called from RUN_MODEL.do

* Model Output: Calculate policy payments
gen CarbonPrice_nominal = CarbonPrice*GDPDeflator/GDPDeflator[$RealYrObsNum]
*			  yearly nominal tax rate relative to base year real value
if $CapTrade == 0 {
    gen NomPmntBillions = CarbonPrice_nominal*Priced_totGHG / 10^3   // tax: yearly nominal payments in $ billions
}
else {
    gen NomPmntBillions = CarbonPrice*Priced_totGHG / 10^3           // allowances: prices already nominal
}
/* EXPLANATION: 
Why "CarbonPrice" is nominal for cap/trade but REAL for tax: 
	Because when policy = tax, CarbonPrice is set to the first-year tax rate, 
	then increased annually by projected CPI.
	But when policy = cap/trade, no such CPI adjustment is done: The price is 
	always given in nominal terms.
Both the tax and the carbon price are discounted using a social discount rate, 
	but that is a different issue. */

gen CumNomPmntBillions = sum(NomPmntBillions)   		// cumulative, non-discounted nominal carbon policy payments by policy year

* Real payments only desired - and only calculate correctly - for a tax:
if $CapTrade == 0 {
	gen RealTaxPmntsBns = CarbonPrice*Priced_totGHG / 10^3
* 			  annual real TAX payments
	gen CumRealTaxPmntsBns = sum(RealTaxPmntsBns)			// cumulative real tax payments by policy year
}
save "${OutputsPath}\\annualdata", replace 

gen dummy = (_n)*(Year == $StartYr + 9)
	quietly summarize dummy
scalar TYR = r(max)		 									// Identify observation number corresponding to 10th year of program

scalar TenYearNomPmntBillions = CumNomPmntBillions[TYR]		// cumulative nominal policy payments over ten-year window.

replace dummy = (_n)*(Year == $StartYr + 4)
	quietly summarize dummy
scalar FYR = r(max)		 									// Identify observation number corresponding to 5th year of program
scalar FiveYearNomPmntBillions = CumNomPmntBillions[FYR]	// cumulative nominal policy payments over FIVE-year window.
drop dummy

if $CapTrade == 0 {
	scalar TenYearRealTaxPmntsBns = CumRealTaxPmntsBns[TYR]		// cumulative real tax payments over ten-year window.
}


* generate policy costs of CO2
gen ECoCO2_pol = ECoCO2 + CarbonPrice
gen ECoCO2Util_pol = ECoCO2Util + CarbonPrice
gen ECoCO2Transp_pol = ECoCO2Transp + CarbonPrice
gen ECoCO2Comp_pol = ECoCO2Comp + CarbonPrice

* rename some output variables to better describe them in output spreadsheet, and get subtotals
local oldnames TotGHGEmiss_HybridBL EnergyCO2Emissions_HybridBL CO2Electricity_HybridBL CO2Transport_HybridBL ///
	CO2Comp_HybridBL OtherGHGEmissions_HybridBL CO2NonEnergy_HybridBL CO2Ag_HybridBL CO2OtherNE_HybridBL TotMethaneEmiss_HybridBL ///
	CH4Landfill_HybridBL CH4CoalMines_HybridBL CH4NatGasOil_HybridBL CH4StatMobile_HybridBL ///
	CH4LandUse_HybridBL CH4Ag_HybridBL CH4Other_HybridBL TotNitrousOxideEmiss_HybridBL N2OAg_HybridBL N2OStatMobile_HybridBL ///
	N2OAdipicNitricAcid_HybridBL N2OLandUse_HybridBL N2Oother_HybridBL HiGWPGasEmiss_HybridBL GWPHFCs_HybridBL ///
	GWPPFCs_HybridBL GWPSF6_HybridBL GWPNF3_HybridBL CO2AssocEmiss_HybridBL CH4AssocEmiss_HybridBL ///
///
	TotGHGEmiss_Covered EnergyCO2Emissions_Covered CO2Electricity_Covered CO2Transport_Covered ///
	CO2Comp_Covered CO2Ag_Covered CO2OtherNE_Covered CH4Landfill_Covered CH4CoalMines_Covered ///
	CH4NatGasOil_Covered CH4StatMobile_Covered CH4LandUse_Covered CH4Ag_Covered CH4Other_Covered N2OAg_Covered N2OStatMobile_Covered ///
	N2OAdipicNitricAcid_Covered N2OLandUse_Covered N2Oother_Covered GWPHFCs_Covered GWPPFCs_Covered GWPSF6_Covered GWPNF3_Covered ///
///
	TotGHGEmiss_NotCovered EnergyCO2Emissions_NotCovered CO2Electricity_NotCovered ///
	CO2Transport_NotCovered CO2Comp_NotCovered CO2Ag_NotCovered CO2OtherNE_NotCovered CH4Landfill_NotCovered ///
	CH4CoalMines_NotCovered CH4NatGasOil_NotCovered CH4StatMobile_NotCovered CH4LandUse_NotCovered CH4Ag_NotCovered CH4Other_NotCovered ///
	N2OAg_NotCovered N2OStatMobile_NotCovered N2OAdipicNitricAcid_NotCovered N2OLandUse_NotCovered N2Oother_NotCovered ///
	GWPHFCs_NotCovered GWPPFCs_NotCovered GWPSF6_NotCovered GWPNF3_NotCovered ///
///
	Priced_totGHG Priced_NRGCO2 Priced_elecCO2 Priced_transpCO2 Priced_compCO2 ///
	Priced_othGHG Priced_agCO2 Priced_otherNECO2 Priced_CH4 Priced_CH4landfill Priced_CH4coal ///
	Priced_CH4NGoil Priced_CH4stnmobl Priced_CH4landuse Priced_CH4Ag Priced_CH4other Priced_N2O Priced_N2OAg ///
	Priced_N2Ostnmobl Priced_N2Oadipic Priced_N2Olanduse Priced_N2Oother Priced_hiGWP Priced_gwpHFC ///
	Priced_gwpPFC Priced_gwpSF6 Priced_gwpNF3

	
local newnames TotGHG_BAU EnergyCO2_BAU ElecCO2_BAU TranspCO2_BAU ///
	CompCO2_BAU OtherGHG_BAU NonEnergCO2_BAU AgCO2_BAU OtherNECO2_BAU Methane_BAU ///
	LandfillCH4_BAU CoMinesCH4_BAU NatGasOilCH4_BAU StatMobCH4_BAU ///
	LandUseCH4_BAU AgCH4_BAU OtherCH4_BAU NitrsOx_BAU AgN2O_BAU StatMobN2O_BAU ///
	AdipicNitrAcN2O_BAU LandUseN2O_BAU OtherN2O_BAU HiGWP_BAU HFCs_BAU ///
	PFCs_BAU SF6_BAU NF3_BAU FugCO2_BAU FugCH4_BAU ///
///
	TotGHG_Cov EnergyCO2_Cov ElecCO2_Cov TranspCO2_Cov CompCO2_Cov AgCO2_Cov ///
	OtherNECO2_Cov LandfillCH4_Cov CoMinesCH4_Cov NatGasOilCH4_Cov StatMobCH4_Cov ///
	LandUseCH4_Cov AgCH4_Cov OtherCH4_Cov AgN2O_Cov StatMobN2O_Cov ///
	AdipicNitrAcN2O_Cov LandUseN2O_Cov OtherN2O_Cov HFCs_Cov PFCs_Cov SF6_Cov NF3_Cov ///
///
	TotGHG_NoCov EnergyCO2_NoCov ElecCO2_NoCov TranspCO2_NoCov CompCO2_NoCov AgCO2_NoCov ///
	OtherNECO2_NoCov LandfillCH4_NoCov CoMinesCH4_NoCov NatGasOilCH4_NoCov StatMobCH4_NoCov ///
	LandUseCH4_NoCov AgCH4_NoCov OtherCH4_NoCov AgN2O_NoCov StatMobN2O_NoCov ///
	AdipicNitrAcN2O_NoCov LandUseN2O_NoCov OtherN2O_NoCov HFCs_NoCov PFCs_NoCov SF6_NoCov NF3_NoCov ///
///
	totGHG_pol NRGCO2_pol elecCO2_pol transpCO2_pol compCO2_pol ///
	othGHG_pol agCO2_pol otherNECO2_pol CH4_pol CH4landfill_pol CH4coal_pol ///
	CH4NGoil_pol CH4stnmobl_pol CH4landuse_pol CH4Ag_pol CH4other_pol N2O_pol N2OAg_pol ///
	N2Ostnmobl_pol N2Oadipic_pol N2Olanduse_pol N2Oother_pol hiGWP_pol gwpHFC_pol ///
	gwpPFC_pol gwpSF6_pol gwpNF3_pol

local i = 1
foreach old of local oldnames {
    local new : word `i' of `newnames'
    rename `old' `new'
    local i = `i' + 1
}


* Calculate subtotals of covered, noncovered emissions
gen NonEnergCO2_Cov = AgCO2_Cov + OtherNECO2_Cov
gen NonEnergCO2_NoCov = AgCO2_NoCov + OtherNECO2_NoCov
gen Methane_Cov = LandfillCH4_Cov + CoMinesCH4_Cov + NatGasOilCH4_Cov + ///
				  StatMobCH4_Cov + LandUseCH4_Cov + AgCH4_Cov + OtherCH4_Cov 
gen Methane_NoCov = LandfillCH4_NoCov + CoMinesCH4_NoCov + NatGasOilCH4_NoCov + ///
				  StatMobCH4_NoCov + LandUseCH4_NoCov + AgCH4_NoCov + OtherCH4_NoCov 
gen NitrousOx_Cov = AgN2O_Cov + StatMobN2O_Cov + AdipicNitrAcN2O_Cov + LandUseN2O_Cov + OtherN2O_Cov 				  
gen NitrousOx_NoCov = AgN2O_NoCov + StatMobN2O_NoCov + AdipicNitrAcN2O_NoCov + LandUseN2O_NoCov + OtherN2O_NoCov
gen HiGWP_Cov = HFCs_Cov + PFCs_Cov + SF6_Cov + NF3_Cov 
gen HiGWP_NoCov = HFCs_NoCov + PFCs_NoCov + SF6_NoCov + NF3_NoCov 
gen OtherGHG_Cov = AgCO2_Cov + OtherNECO2_Cov + Methane_Cov + NitrousOx_Cov + HiGWP_Cov
gen OtherGHG_NoCov = AgCO2_NoCov + OtherNECO2_NoCov + Methane_NoCov + NitrousOx_NoCov + HiGWP_NoCov
gen NonEnergyCO2_pol = agCO2_pol + otherNECO2_pol
gen Dummy = -999999  // for inserting blank lines in output file for reporting purposes //

* Report emissions, prices, and elasticities to external CSV file
local outputVariables Year ///
///
	TotGHG_BAU EnergyCO2_BAU ElecCO2_BAU TranspCO2_BAU CompCO2_BAU ///
	OtherGHG_BAU NonEnergCO2_BAU AgCO2_BAU OtherNECO2_BAU Methane_BAU LandfillCH4_BAU ///
	CoMinesCH4_BAU NatGasOilCH4_BAU StatMobCH4_BAU LandUseCH4_BAU AgCH4_BAU OtherCH4_BAU ///
	NitrsOx_BAU AgN2O_BAU StatMobN2O_BAU AdipicNitrAcN2O_BAU LandUseN2O_BAU OtherN2O_BAU ///
	HiGWP_BAU HFCs_BAU PFCs_BAU SF6_BAU NF3_BAU Dummy ///
///
	TotGHG_Cov EnergyCO2_Cov ElecCO2_Cov TranspCO2_Cov CompCO2_Cov OtherGHG_Cov NonEnergCO2_Cov ///
	AgCO2_Cov OtherNECO2_Cov Methane_Cov LandfillCH4_Cov CoMinesCH4_Cov NatGasOilCH4_Cov StatMobCH4_Cov ///
	LandUseCH4_Cov AgCH4_Cov OtherCH4_Cov NitrousOx_Cov AgN2O_Cov StatMobN2O_Cov ///
	AdipicNitrAcN2O_Cov LandUseN2O_Cov OtherN2O_Cov HiGWP_Cov HFCs_Cov PFCs_Cov SF6_Cov NF3_Cov Dummy ///
///
	TotGHG_NoCov EnergyCO2_NoCov ElecCO2_NoCov TranspCO2_NoCov CompCO2_NoCov OtherGHG_NoCov NonEnergCO2_NoCov ///
	AgCO2_NoCov OtherNECO2_NoCov Methane_NoCov LandfillCH4_NoCov CoMinesCH4_NoCov NatGasOilCH4_NoCov StatMobCH4_NoCov ///
	LandUseCH4_NoCov AgCH4_NoCov OtherCH4_NoCov NitrousOx_NoCov AgN2O_NoCov StatMobN2O_NoCov ///
	AdipicNitrAcN2O_NoCov LandUseN2O_NoCov OtherN2O_NoCov HiGWP_NoCov HFCs_NoCov PFCs_NoCov SF6_NoCov NF3_NoCov Dummy Dummy ///
///
	ECoCO2Util ECoCO2Transp ECoCO2Comp Dummy Dummy ///
	ECoCO2Util_pol ECoCO2Transp_pol ECoCO2Comp_pol Dummy Dummy ///
///
	CarbonPrice CarbonPrice_nominal Dummy ///
	ElastElec ElastTrans ElastComp Dummy ///
///
	totGHG_pol NRGCO2_pol elecCO2_pol transpCO2_pol compCO2_pol ///
	othGHG_pol NonEnergyCO2_pol agCO2_pol otherNECO2_pol CH4_pol CH4landfill_pol CH4coal_pol ///
	CH4NGoil_pol CH4stnmobl_pol CH4landuse_pol CH4Ag_pol CH4other_pol N2O_pol N2OAg_pol ///
	N2Ostnmobl_pol N2Oadipic_pol N2Olanduse_pol N2Oother_pol hiGWP_pol gwpHFC_pol ///
	gwpPFC_pol gwpSF6_pol gwpNF3_pol ///
///
	FugCO2_BAU FugCH4_BAU ECoCO2 ECoCO2_pol ElastAll GDPDeflator CPIindex 

 outsheet `outputVariables' using "${OutputsPath}\\${PolicyRun}_CPM_outputs.csv", comma replace
 
 

** Report key results for ten-year budget window to external file
keep if (Year >= $StartYr) & (Year < $StartYr + 10)
local outputVariables Year ///
	CarbonPrice CarbonPrice_nominal totGHG_pol NomPmntBillions
outsheet `outputVariables' using "${OutputsPath}\\${PolicyRun}_TenYearAnnuals.csv", comma replace

file open TestOutput using "${OutputsPath}\\${PolicyRun}_TenYearTOTALS.txt", write replace
if $CapTrade == 0 {
	file write TestOutput 																											///
					  ("Total Nominal Payments From Carbon Tax, billions, Ten-Year Window: ") ///
							(TenYearNomPmntBillions) _newline  ///	
					  ("Total Nominal Payments From Carbon Tax, billions, FIVE-Year Window: ") ///
							(FiveYearNomPmntBillions) _newline _newline ///
					  ("Total Real Payments From Carbon Tax, billions, Ten-Year Window: ") ///
							(TenYearRealTaxPmntsBns) _newline  ///						  
					  ("Cap/Trade? ") (${CapTrade}) _newline ///
					  ("Initial Carbon Tax: ") (${CarbonTax}) _newline ///
					  ("Discount Rate: ") (${Discount}) _newline ///
					  ("Exclude Gasoline: ") (${ExcludeGasoline}) _newline ///
					  ("Real For ") (${RealForYear}) _newline ///
					  ("Policy Start Year: ") (${StartYr}) _newline ///
					  ("Policy Announce Year: ") (${PAnnounceYr}) _newline ///
					  ("Year Assoc Emiss First Taxed: ") (${AEmissFrstTax}) _newline ///
					  ("Carbon Fee Units (1 = mt, 2 = short tons): ") (${CFeeUnits}) _newline ///
  					  ("Taxes Rounded? (0 = no, 1 = simple, 2 = compound): ") (${TaxRounding}) _newline ///
					  ("Rounding Units (0 = cent, 1 = dollar): ") (${RoundUnits}) _newline ///
					  ("LDC Correction? (Local Distn Co's) (1 = 0% correction, 0.95 = 5.4% correx, 0.88 = 15% ): ") ///
							(${LDCcorrex}) _newline ///
					  ("Sectoral Analysis? ") (${Sector}) _newline ///
					  ("Use After-Tax C Prices? ") (${AfterTaxCPrice}) _newline ///
					  ("Weak Fugitive CH4 Incents? ") (${WeakFugCH4Incents}) _newline ///
					  ("Fugitive CO2 and CH4 Directly Taxed? ") (${CoverFugitives}) _newline ///
					  ("Fugitive CO2 Indirectly Taxed? ") (${IndTaxAssocCO2}) _newline ///
					  ("Fugitive CH4 Indirectly Taxed? ") (${IndTaxAssocCH4}) _newline ///
					  ("Fugitive Fluorinated Gases Directly Taxed? ") (${CoverFLgases}) _newline ///
					  ("% of C Tax Rate Applied to FL gases? ") (${TaxPctFLgas})
	}
else if $CapTrade == 1 {
file write TestOutput ("Total Nominal Payments From Allowance Sales, billions, Ten-Year Window: ") ///
							(TenYearNomPmntBillions) _newline  ///	
					  ("Total Nominal Payments From Allowance Sales, FIVE-Year Window: ") ///
							(FiveYearNomPmntBillions) _newline _newline ///	
					  ("Banked allowances in ") (${PolicyTargetYr}) (": ") (CBw) _newline ///
					  ("Start-Year carbon price to achieve that: ") (CPw) _newline ///
					  ("Number of iterations to find that price: ") (loop - 1) _newline ///
					  ("Cap/Trade? ") (${CapTrade}) _newline ///
					  ("Discount Rate: ") (${Discount}) _newline ///
					  ("Exclude Gasoline: ") (${ExcludeGasoline}) _newline ///
					  ("Real For ") (${RealForYear}) _newline ///
					  ("Policy Start Year: ") (${StartYr}) _newline ///
					  ("Policy Announce Year: ") (${PAnnounceYr}) _newline ///
					  ("Year Assoc Emiss First Taxed: ") (${AEmissFrstTax}) _newline ///
					  ("Carbon Fee Units (1 = mt, 2 = short tons): ") (${CFeeUnits}) _newline ///
  					  ("Taxes Rounded? (0 = no, 1 = simple, 2 = compound) ") (${TaxRounding}) _newline ///
					  ("Rounding Units (0 = cent, 1 = dollar): ") (${RoundUnits}) _newline ///
					  ("LDC Correction? (Local Distn Co's) (1 = 0% correction, 0.95 = 5.4% correx, 0.88 = 15% ) ") ///
							(${LDCcorrex}) _newline ///
					  ("Sectoral Analysis? ") (${Sector}) _newline ///
					  ("Use After-Tax C Prices? ") (${AfterTaxCPrice}) _newline ///
					  ("Weak Fugitive CH4 Incents? ") (${WeakFugCH4Incents}) _newline ///
					  ("Fugitive CO2 and CH4 Directly Taxed? ") (${CoverFugitives}) _newline ///
					  ("Fugitive CO2 Indirectly Taxed? ") (${IndTaxAssocCO2}) _newline ///
					  ("Fugitive CH4 Indirectly Taxed? ") (${IndTaxAssocCH4}) _newline ///
					  ("Fugitive Fluorinated Gases Directly Taxed? ") (${CoverFLgases}) _newline ///
					  ("% of C Tax Rate Applied to FL gases? ") (${TaxPctFLgas})
	}
file close TestOutput
