# Technology Adoption and Economic Growth

This project compares GDP per capita growth and growth in five technologies across countries from 1970 to 2000.

## Run in Stata

Open Stata, set the working directory to the folder containing this README, and run:

```stata
do technology_growth.do
```

The do-file uses built-in Stata commands and runs from the two raw files in `data/`. It was checked in Stata/SE 18.

## Files

| File | Description |
| --- | --- |
| `data/pwt1001.dta` | Raw Penn World Table 10.01 data for GDP, population, human capital, and investment. [Source](https://www.rug.nl/ggdc/productivity/pwt/pwt-releases/pwt1001?lang=en) |
| `data/chat.dta` | Raw Cross-country Historical Adoption of Technology data by Diego Comin and Bart Hobijn. [Source](https://data.nber.org/data-appendix/w15319/chat.dta) |
| `technology_growth.do` | Cleans and merges the data, calculates growth, compares the two groups, runs OLS, and exports the graph. |
| `technology_growth.log` | Stata log with the merge results, growth comparison, regression, and summary statistics. |
| `electricity_and_gdp_growth.png` | Scatterplot of electricity production growth and GDP per capita growth. |
| `Technology Adoption and Economic Growth.docx` | Memo describing the data, methods, and results. |
