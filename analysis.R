# ============================================================
# The Employment Effects of Tariff Increases: A VAR-Based Analysis
# Business Forecasting | University of New Haven | Fall 2025
# Author: Sowrav Anilkumar
# ============================================================

# ── Libraries ────────────────────────────────────────────────
library(fredr)       # FRED API data retrieval
library(vars)        # VAR modeling
library(ggplot2)     # Plotting
library(dplyr)       # Data manipulation
library(tidyr)       # Data reshaping
library(lubridate)   # Date handling

# ── FRED API Key ─────────────────────────────────────────────
# Register for a free API key at: https://fred.stlouisfed.org/docs/api/api_key.html
# Then set it here:
fredr_set_key("YOUR_FRED_API_KEY")

# ── 1. Data Retrieval ─────────────────────────────────────────
# Fetch quarterly series from FRED
imports       <- fredr("IMPGS",              frequency = "q")   # Imports of goods & services
customs       <- fredr("B235RC1Q027SBEA",    frequency = "q")   # Customs duties
employment    <- fredr("PAYEMS",             frequency = "q",
                       aggregation_method = "avg")              # Total non-farm employment
interest      <- fredr("IRLTLT01USM156N",    frequency = "q",
                       aggregation_method = "avg")              # 10-yr govt bond yield
gdp           <- fredr("GDP",                frequency = "q")   # GDP

# ── 2. Construct Variables ────────────────────────────────────
df <- imports %>%
  select(date, imports = value) %>%
  inner_join(customs    %>% select(date, customs   = value), by = "date") %>%
  inner_join(employment %>% select(date, employment= value), by = "date") %>%
  inner_join(interest   %>% select(date, interest  = value), by = "date") %>%
  inner_join(gdp        %>% select(date, gdp       = value), by = "date") %>%
  filter(!is.na(imports), !is.na(customs), !is.na(employment),
         !is.na(interest), !is.na(gdp)) %>%
  mutate(
    tariff_rate    = (customs / imports) * 100,          # Effective tariff rate (%)
    tariff_rev_gdp = (customs / gdp)    * 100,           # Tariff revenue as % of GDP
    emp_log        = log(employment)                     # Log employment
  )

# ── 3. VAR Model A: Tariff Rate → Employment ─────────────────
var_data_rate <- df %>%
  select(emp_log, tariff_rate, interest) %>%
  as.data.frame()

# Select optimal lag length
lag_select_rate <- VARselect(var_data_rate, lag.max = 8, type = "const")
optimal_lag_rate <- lag_select_rate$selection["AIC(n)"]
cat("Optimal lag (Tariff Rate model):", optimal_lag_rate, "\n")

# Fit VAR
var_rate <- VAR(var_data_rate, p = optimal_lag_rate, type = "const")
summary(var_rate)

# Impulse Response Function: Tariff Rate Shock → Employment
irf_rate <- irf(var_rate,
                impulse   = "tariff_rate",
                response  = "emp_log",
                n.ahead   = 20,
                boot      = TRUE,
                ci        = 0.95,
                runs      = 100)

# Plot IRF
plot(irf_rate,
     main = "IRF: Tariff Rate Shock → Employment",
     ylab = "emp_log",
     xlab = "Quarters")

# ── 4. VAR Model B: Tariff Revenue (% GDP) → Employment ──────
var_data_rev <- df %>%
  select(emp_log, tariff_rev_gdp, interest) %>%
  as.data.frame()

lag_select_rev <- VARselect(var_data_rev, lag.max = 8, type = "const")
optimal_lag_rev <- lag_select_rev$selection["AIC(n)"]
cat("Optimal lag (Tariff Revenue model):", optimal_lag_rev, "\n")

var_rev <- VAR(var_data_rev, p = optimal_lag_rev, type = "const")
summary(var_rev)

# Impulse Response Function: Tariff Revenue Shock → Employment
irf_rev <- irf(var_rev,
               impulse   = "tariff_rev_gdp",
               response  = "emp_log",
               n.ahead   = 20,
               boot      = TRUE,
               ci        = 0.95,
               runs      = 100)

plot(irf_rev,
     main = "IRF: Tariff Revenue (% GDP) Shock → Employment",
     ylab = "emp_log",
     xlab = "Quarters")

# ── 5. 12-Quarter Employment Forecast ─────────────────────────
forecast_rev <- predict(var_rev, n.ahead = 12, ci = 0.95)

# Extract forecast values for employment
emp_forecast <- forecast_rev$fcst$emp_log
n_hist       <- nrow(var_data_rev)
last_date    <- df$date[nrow(df)]
forecast_dates <- seq(last_date, by = "quarter", length.out = 13)[-1]

# Build combined actual + forecast data frame
actual_df <- data.frame(
  date  = df$date,
  value = df$emp_log,
  type  = "Actual"
)

forecast_df <- data.frame(
  date  = forecast_dates,
  value = emp_forecast[, "fcst"],
  type  = "Forecast"
)

combined_df <- bind_rows(actual_df, forecast_df)

# Plot forecast
ggplot(combined_df, aes(x = date, y = exp(value), color = type, linetype = type)) +
  geom_line(size = 0.8) +
  scale_color_manual(values = c("Actual" = "#E05C3A", "Forecast" = "#4BACC6")) +
  scale_linetype_manual(values = c("Actual" = "solid", "Forecast" = "dashed")) +
  labs(
    title = "Employment: Actual + VAR Forecast",
    x     = "Date",
    y     = "Employment (Level)",
    color = "type",
    linetype = "type"
  ) +
  theme_minimal()

# ── 6. Save outputs ───────────────────────────────────────────
# Uncomment to save plots as PNG files:
# ggsave("outputs/irf_tariff_rate.png",    plot = last_plot(), width = 8, height = 5)
# ggsave("outputs/irf_tariff_revenue.png", plot = last_plot(), width = 8, height = 5)
# ggsave("outputs/employment_forecast.png",plot = last_plot(), width = 8, height = 5)

cat("\nAnalysis complete.\n")
