# CBO's Carbon Price Model

CBO's Carbon Price Model (CPM) estimates the amount by which policies that put a price on U.S. greenhouse gas (GHG) emissions would reduce those emissions. The model also calculates how much would be collected in payments from emitters under such policies. Those collections would be a gross total that does not account for the effects those payments would have on tax revenues elsewhere in the economy.

The model starts with baseline emissions projections through 2060, applies a price on carbon (an allowance price or a tax) to the emissions covered by the policy, and estimates the resulting emissions reductions using price elasticities. Payments are calculated as the carbon price (or permit price) multiplied by the covered emissions that remain after the price response. The scope of the model's policy coverage is all emissions of greenhouse gases included in the "[Greenhouse Gas Inventory and Analysis for the United States](https://ghgi.cgs.umd.edu/Web%20Content/Chapters/GHGIA_FullReport_2026_v2.pdf)" published by the University of Maryland (formerly by EPA). (Modeled policies can exclude specific gases as may be called for in proposed legislation.) See [covered_GHGs.md](./docs/covered_GHGs.md) for the full roster of GHGs covered in the CPM.

Sample results produced by this release are provided with the model, in the `outputs` folder.

The CPM takes input data from an associated CSV file (see [input_data.md](./docs/input_data.md)). The estimation of CO2 price elasticities used in the model is described in Ron Gecan, "[How CO2 Emissions Would Respond to a Tax or Allowance Price: An Update](https://www.cbo.gov/publication/41745)," CBO Working Paper 2021-16. For non-CO2 gases, CBO drew on a pair of EPA studies ([*Global Mitigation of Non-CO2 Greenhouse Gases*](https://nepis.epa.gov/Exe/ZyPDF.cgi/2000ZLD2.PDF?Dockey=2000ZLD2.PDF), EPA 430-R-06-005 (June 2006), and [*Greenhouse Gas Mitigation Potential in U.S. Forestry and Agriculture*](https://nepis.epa.gov/Exe/ZyPDF.cgi/P100GO8M.PDF?Dockey=P100GO8M.PDF), EPA 430-R-05-006 (November 2005)) presenting estimates of the engineering costs of reducing emissions using a variety of current or anticipated technologies. Background documentation is in the `docs` folder in this repository.

There are many abbreviations and initialisms used throughout the code and documentation for this model. A table of those appears in [abbreviations.md](./docs/abbreviations.md).

**`model/`** contains `RUN_MODEL.do` and the do-files it calls.

**`inputs/`** contains one input file, named `CPM_InputData2026.csv`.

**`outputs/`** contains results from model runs. Each uniquely-named model run produces three output files plus a data file: `<run_name>_CPM_outputs.csv`, `<run_name>_TenYearAnnuals.csv`, `<run_name>_TenYearTOTALS.txt`, and `annualdata.dta`. The first two files are in CSV format and the third is a text file. In these file names, `<run_name>` stands for the name you give the run (for example, `2026Tax15Pct8`). To avoid overwriting the output files, a new run name must be specified (in `set_parameters.do`) every time a different policy is simulated (that is, every time a policy parameter is changed in `set_parameters.do`). The data file is, by design, overwritten after each policy run.

**`docs/`** contains the [covered_GHGs.md](./docs/covered_GHGs.md), [abbreviations.md](./docs/abbreviations.md), [model_parameters.md](./docs/model_parameters.md), [input_data.md](./docs/input_data.md), and [methodology_notes.md](./docs/methodology_notes.md).

## How to run the model

The model runs in Stata version 18.0 for Windows and earlier versions back at least to version 14.2. Running the model on macOS or Linux would require editing the paths in `RUN_MODEL.do`.

The model can be run in two modes:

* **Cap and trade.** The user specifies allowance allocations, emissions targets, and banking rules, and the model finds the equilibrium allowance price: it searches for the price at which the number of allowances banked in the policy's final year meets a user-specified goal.

* **Carbon tax.** The user specifies an initial tax rate in dollars per metric ton of CO2-equivalent emissions. The model projects the tax rate forward by adjusting it for projected inflation and projected real growth, then applies that projected tax rate and a set of price elasticities to projected GHG emissions.

In either mode, collected payments are calculated as price*quantity under the policy. However, a policy's net effects on federal revenues, combining those collections with associated revenue offsets elsewhere in the economy, would be estimated by the Joint Committee on Taxation.

To run the model:

1. **Set the model path.** Open `model/RUN_MODEL.do` and edit the `ModelPath` global (line 5) so that it contains the full path to the `model` folder on your computer.

2. **Choose the input file.** In the same file, set `InputDataFile` to the name of the CSV file in the `inputs` folder. The code in this release is set to read `CPM_InputData2026.csv`.

3. **Set the policy.** Edit `model/set_parameters.do` (by changing the policy settings - for example, the initial carbon tax and rate of increase - as desired). **Assign a unique `PolicyRun` value (run name) for each unique set of policy parameters**, because that name is used for the associated output files, which would be OVERWRITTEN if the run name (`PolicyRun`) were re-used.

4. **Run `RUN_MODEL.do`** in Stata. A carbon-tax run makes one pass through the main calculation. A cap-and-trade run makes repeated passes while it searches for the equilibrium allowance price, displaying its progress on screen.

## What to expect for output

The model writes four files to the `outputs` folder. Files whose names begin with the run name are overwritten if you reuse that name.

| File | Contents |
|---|---|
| `<run_name>_CPM_outputs.csv` | Annual results: baseline (`_BAU`), covered (`_Cov`), and uncovered (`_NoCov`) emissions by gas and sector; baseline and with-policy cost of embedded CO2; real and nominal carbon price; elasticities; emissions with the policy (`_pol`); and the GDP deflator and CPI. Dummy columns filled with -999999 separate logical groupings of output variables. |
| `<run_name>_TenYearAnnuals.csv` | For each of the first ten policy years: carbon price (real and nominal), total GHG emissions with the policy, and nominal policy payments in billions of dollars. |
| `<run_name>_TenYearTOTALS.txt` | Total policy payments over five- and ten-year windows and a record of all of the policy settings used in the run. For cap-and-trade runs it also reports the number of banked allowances, the start-year allowance price, and the number of search iterations. |
| `annualdata.dta` | Stata-format annual dataset. The file has the same name for every run and is overwritten each time. The file is created as a reference in case the user wishes to compare against the CSV source data. It is not included in the file repository. |

For a carbon tax, `CarbonPrice` is expressed in dollars of `RealForYear`, and nominal policy payments are calculated using the projected GDP deflator. For cap and trade, allowance prices are nominal. Payments are gross of offsetting changes in other tax revenues. Emissions are in millions of metric tons of CO2 equivalent, and payments in the ten-year files are in billions of dollars. `BAU` in output variable names refers to the baseline projection without the policy.

## Acknowledgements

CBO's Carbon Price Model is maintained by **Ron Gecan** and **David Austin** of the Microeconomic Studies Division. **Evan Herrnstadt** reviewed the code.

CBO staff used generative artificial intelligence tools to help write the documentation in this repository. Staff reviewed all materials here and CBO is responsible for the final work. Results and analytic appropriateness were verified only for the analyses identified in this repository.

## Contact

Questions about the data, computer code, and documentation may be directed to CBO's Office of Communications at communications@cbo.gov.

CBO will respond to inquiries as its workload permits.
