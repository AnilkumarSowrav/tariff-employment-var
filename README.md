# Employment Effects of Tariff Increases: A VAR-Based Analysis

**Course:** Business Forecasting | University of New Haven | Fall 2025  
**Author:** Sowrav Anilkumar  

---

## Overview

This project examines whether U.S. tariff increases lead to meaningful gains in domestic employment. Using a Vector Autoregression (VAR) framework and macroeconomic data from the Federal Reserve (FRED), the analysis models the dynamic relationship between tariff policy and labor market outcomes.

The findings show that tariff shocks produce a small, positive employment response within the first quarter — but the effect remains modest and is gradually overshadowed by broader macroeconomic forces.

---

## Research Questions

1. How does an increase in the **effective tariff rate** affect U.S. employment over time?
2. How does an increase in **tariff revenues as a share of GDP** affect U.S. employment over time?

---

## Data

All data sourced from [FRED (Federal Reserve Economic Data)](https://fred.stlouisfed.org/):

| Series ID | Description |
|-----------|-------------|
| `IMPGS` | Imports of Goods and Services |
| `B235RC1Q027SBEA` | Customs Duties collected by the U.S. government |
| `PAYEMS` | Total Non-Farm Employment |
| `IRLTLT01USM156N` | Interest Rates, Long-Term (10-Year Government Bond Yield) |
| `GDP` | Gross Domestic Product (quarterly) |

**Derived variables:**
- `Tariff Rate (%)` = (Customs Duties / Imports) × 100
- `Tariff Revenue (% GDP)` = (Customs Duties / GDP) × 100
- `emp_log` = log(Employment)

---

## Methodology

- **Model:** Vector Autoregression (VAR)
- **Lag selection:** AIC criterion (up to 8 lags)
- **Tools:** R — `vars`, `fredr`, `ggplot2`, `dplyr`
- **Identification:** Recursive (Cholesky) ordering
- **Bootstrap CI:** 95% confidence intervals, 100 runs

Two separate VAR models are estimated:
- **Model A:** `[emp_log, tariff_rate, interest]`
- **Model B:** `[emp_log, tariff_rev_gdp, interest]`

---

## Key Results

### Impulse Response: Tariff Rate Shock → Employment
A one-standard-deviation shock to the tariff rate produces a positive but small employment response, beginning within the first quarter and growing slowly over a 20-quarter horizon. The effect remains well within the confidence bands and does not suggest large-scale job creation.

### Impulse Response: Tariff Revenue Shock → Employment
Similar to the tariff rate shock, a revenue shock generates a modest and gradual increase in employment. The response is positive but limited, with wide confidence intervals at longer horizons reflecting substantial uncertainty.

### 12-Quarter Employment Forecast
The VAR forecast projects a slow, steady continuation of the historical employment trend, with no sharp acceleration. This suggests that tariff changes do not constitute a dominant force in the labor market outlook.

---

## Conclusion

Tariff increases have historically produced only minor, short-lived employment gains. While the direction of the effect is positive, the magnitude is too small to support the claim that tariff policy is an effective tool for large-scale job creation. Broader macroeconomic forces — not trade policy — appear to be the primary drivers of U.S. employment levels.

**Limitations:** The VAR framework does not capture supply chain disruptions, consumer price effects, investment behavior changes, or international retaliation — all of which could materially affect the true employment impact of tariff shocks.

---

## How to Run

1. Clone this repository
2. Install required R packages:
```r
install.packages(c("fredr", "vars", "ggplot2", "dplyr", "tidyr", "lubridate"))
```
3. Get a free FRED API key at [https://fred.stlouisfed.org/docs/api/api_key.html](https://fred.stlouisfed.org/docs/api/api_key.html)
4. Add your API key to `analysis.R` where indicated
5. Run `analysis.R`

---

## Repository Structure

```
tariff-employment-var/
├── analysis.R        # Full R script — data retrieval, VAR models, IRFs, forecast
├── README.md         # Project documentation
└── outputs/          # (Optional) Save plots here
```
