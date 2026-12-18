*------------------------------------------------------------------------------------
* Read pseudo-elasticities
*------------------------------------------------------------------------------------
* Called from RUN_MODEL.do

*------------------------------------------------------------------------------------
* READ IN coefficients for PctRedux calculations (pseudo-elasticities)
*
* 	These coeffs are from 2007 emission-response regressions and require $2007 prices
*------------------------------------------------------------------------------------
* N2O from Nitric & Adipic Acid
global NOAdipic1 =  0.5620259	// regression coefficient on log(price)				
global NOAdipic2 =  2.1336510	// log(time)
global NOAdipic3 = -0.0968955	// log(price)*log(time)
global NOAdipic4 = -0.2438192	// log(time)^2
global NOAdipic5 = -0.0219112	// log(price)^2
global NOAdipic6 = -5.0868430	// constant

#delimit ;
/* CH4 from Landfills				CH4 from Coalmines					CH4 from Natural Gas & Oil $Sectors*/ ;		
global CHLandfill1 =  5.8816520;	global CHCoalmine1 =  2.0939010;	global CHNatGas1 =  0.4713792;	
global CHLandfill2 =  2.2909800;	global CHCoalmine2 =  2.2931840;	global CHNatGas2 =  2.1289960;
global CHLandfill3 = -0.1124041;	global CHCoalmine3 = -0.0903327;	global CHNatGas3 = -0.0967891;
global CHLandfill4 = -0.2608947;	global CHCoalmine4 = -0.2773957;	global CHNatGas4 = -0.2428489;
global CHLandfill5 = -0.7027304;	global CHCoalmine5 = -0.2268711;	global CHNatGas5 =  0.0749305;
global CHLandfill6 = -15.7231600;	global CHCoalmine6 = -8.1959730;	global CHNatGas6 = -7.9371510;
	
/* N2O/CH4 from Ag & Forestry		HFCs								PFCs, SF6, and NF3 */ ;
global CHAgForest1 =  3.4727150;	global HFC1 =  1.4580240;			global PFCs1 =  0.1392244;		
global CHAgForest2 =  1.4117430;	global HFC2 =  4.4589580;			global PFCs2 = -0.4098272;
global CHAgForest3 = -0.3971100;	global HFC3 = -0.0284417;			global PFCs3 =  0.1823328;
global CHAgForest4 = -0.0322797;	global HFC4 = -0.6314136;			global PFCs4 =  0.0000000;
global CHAgForest5 = -0.1193889;	global HFC5 = -0.1669533;			global PFCs5 =  0.0000000;
global CHAgForest6 = -13.7689000;	global HFC6 = -11.7386800;			global PFCs6 = -2.5317190;	
		
/* CO2 from Ag & Forestry			Int'l Forestry, G2 countries		Int'l Non-Forestry, G2 countries */ ;	
global COAgForest1 =  5.1084230;	global IntlForest1 =  1.797880;		global IntlNonForest1 =  1.828226;	
global COAgForest2 = -3.6971780;	global IntlForest2 = -2.027630;		global IntlNonForest2 = -6.229272;		
global COAgForest3 = -0.0309065;	global IntlForest3 = -0.010533;		global IntlNonForest3 = -0.293469;		
global COAgForest4 =  0.5846519;	global IntlForest4 =  0.364516;		global IntlNonForest4 =  1.483890;			
global COAgForest5 = -0.4992118;	global IntlForest5 = -0.142697;		global IntlNonForest5 = -0.118193;		
global COAgForest6 =  0.0000000;	global IntlForest6 =  7.069949;		global IntlNonForest6 = 11.952350;			
# delimit cr
