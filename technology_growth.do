* Technology adoption and GDP per capita growth, 1970–2000
* Anders Neuenschwander
* Run from the folder that contains this do-file and data/.

clear all
set more off
capture log close
log using "technology_growth.log", replace text

* Clean country names so they match Penn World Table.
use "data/chat.dta", clear
keep if inrange(year, 1970, 2000)
keep country_name year ag_tractor radio elecprod telephone vehicle_car
rename country_name country
replace country = "Bolivia (Plurinational State of)" if country == "Bolivia"
replace country = "Bosnia and Herzegovina" if country == "Bosnia-Herzegovina"
replace country = "Myanmar" if country == "Burma"
replace country = "D.R. of the Congo" if country == "Democratic Republic of the Congo"
replace country = "China, Hong Kong SAR" if country == "Hong Kong"
replace country = "Iran (Islamic Republic of)" if country == "Iran"
replace country = "Côte d'Ivoire" if country == "Ivory Coast"
replace country = "Lao People's DR" if country == "Laos"
replace country = "North Macedonia" if country == "Macedonia"
replace country = "Republic of Moldova" if country == "Moldova"
replace country = "Congo" if country == "Republic of the Congo"
replace country = "Russian Federation" if country == "Russia"
replace country = "Slovakia" if country == "Slovak Republic"
replace country = "Republic of Korea" if country == "South Korea"
replace country = "Eswatini" if country == "Swaziland"
replace country = "Syrian Arab Republic" if country == "Syria"
replace country = "U.R. of Tanzania: Mainland" if country == "Tanzania"
replace country = "Venezuela (Bolivarian Republic of)" if country == "Venezuala"
replace country = "Viet Nam" if country == "Vietnam"
isid country year
tempfile chat
save `chat'

* Keep PWT countries for the GDP comparison, even without CHAT data.
use "data/pwt1001.dta", clear
keep if inrange(year, 1970, 2000)
keep countrycode country year rgdpna pop hc csh_i
merge 1:1 country year using `chat'
tab country if _merge == 2
drop if _merge == 2
drop _merge

gen developed = inlist(countrycode, "FRA", "DEU", "ITA", "JPN", "GBR", "USA")
label define groups 0 "Non-developed" 1 "Developed"
label values developed groups

* F. means next year and leaves gaps missing.
encode countrycode, gen(country_id)
xtset country_id year
gen gdp_pc = rgdpna / pop if pop > 0 & pop < .
gen gdp_growth = 100 * (F.gdp_pc / gdp_pc - 1) if gdp_pc > 0 & gdp_pc < .
gen log_gdp_pc = ln(gdp_pc)

* Divide technology totals by population before calculating growth.
foreach tech in ag_tractor radio elecprod telephone vehicle_car {
    gen `tech'_pc = `tech' / pop if pop > 0 & pop < . & `tech' >= 0
    gen `tech'_growth = 100 * (F.`tech'_pc / `tech'_pc - 1) if `tech'_pc > 0 & `tech'_pc < .
}
drop if year == 2000

* Population-weighted averages use the available observations for each measure.
preserve
collapse (mean) gdp_growth ag_tractor_growth radio_growth elecprod_growth ///
    telephone_growth vehicle_car_growth [aw=pop], by(developed)
list developed gdp_growth ag_tractor_growth radio_growth elecprod_growth ///
    telephone_growth vehicle_car_growth, noobs clean
restore

* Control for starting income, human capital, investment share, and year.
regress gdp_growth ag_tractor_growth radio_growth elecprod_growth ///
    telephone_growth vehicle_car_growth log_gdp_pc hc csh_i i.year, vce(cluster country_id)

* Summary statistics and graph use the regression sample.
gen regression_sample = e(sample)
tabstat gdp_growth ag_tractor_growth radio_growth elecprod_growth ///
    telephone_growth vehicle_car_growth log_gdp_pc hc csh_i if regression_sample, ///
    statistics(n mean sd min max) columns(statistics)

twoway (scatter gdp_growth elecprod_growth if regression_sample, msize(tiny)) ///
    (lfit gdp_growth elecprod_growth if regression_sample), ///
    xtitle("Electricity production per capita growth (%)") ///
    ytitle("GDP per capita growth (%)") legend(off)
graph export "electricity_and_gdp_growth.png", width(1600) replace

log close
