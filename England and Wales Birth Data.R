# Install and load required packages
install.packages("readxl")
install.packages("forecast")
install.packages("ggplot2")
install.packages("tseries")

library(readxl)
library(forecast)
library(ggplot2)
library(tseries)

# Setting working directory 
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))


# Created output folders

if (!dir.exists("outputs")) dir.create("outputs")
if (!dir.exists("outputs/plots")) dir.create("outputs/plots")
if (!dir.exists("outputs/summaries")) dir.create("outputs/summaries")
if (!dir.exists("outputs/accuracy")) dir.create("outputs/accuracy")
if (!dir.exists("outputs/data")) dir.create("outputs/data")

# 2. Import and clean data 

birth_raw <- read_excel("Vital statistics in the UK.xlsx",
                        sheet = "Birth",
                        skip  = 5)

birth_clean <- birth_raw[!is.na(birth_raw$Year), ]
birth_clean$Year <- as.numeric(birth_clean$Year)

head(birth_raw)
names(birth_raw)

ew_births <- birth_clean[, c("Year",
                             "Number of live births: England and Wales")]
colnames(ew_births) <- c("Year", "Births_EW")

head(ew_births)
tail(ew_births)

# Save clean data
write.csv(ew_births, "outputs/data/clean_births_EW.csv", row.names = FALSE)

# Summary stats 
summary(ew_births$Births_EW)

# 3. Create time series object --------------------------------------------

births_ts <- ts(ew_births$Births_EW,
                start = min(ew_births$Year),
                end   = max(ew_births$Year),
                frequency = 1)

# Printed time series 
print(births_ts)

# 4. Exploratory data analysis 

births_df <- data.frame(Births = ew_births$Births_EW)

# 4.1 Time series plot 
p_ts <- autoplot(births_ts) +
  ggtitle("Annual Number of Live Births – England & Wales") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/time_series.png", plot = p_ts, width = 7, height = 4)

# 4.2 Histogram of annual births 
p_hist <- ggplot(births_df, aes(x = Births)) +
  geom_histogram(binwidth = 20000, colour = "black", fill = "lightblue") +
  ggtitle("Histogram of Annual Births") +
  xlab("Number of live births") + ylab("Frequency")
ggsave("outputs/plots/hist_births.png", plot = p_hist, width = 7, height = 4)

# 4.3 Boxplot 
p_box <- ggplot(births_df, aes(y = Births)) +
  geom_boxplot(fill = "lightgreen") +
  ggtitle("Boxplot of Annual Births") +
  ylab("Number of live births")
ggsave("outputs/plots/boxplot_births.png", plot = p_box, width = 4, height = 5)

# 4.4 Moving Average plot 
births_ma3 <- ma(births_ts, order = 3, centre = TRUE)
p_ma <- autoplot(cbind(Births = births_ts, MA3 = births_ma3)) +
  ggtitle("Births and 3-Year Moving Average – England & Wales") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/moving_average.png", plot = p_ma, width = 7, height = 4)


# 4.5 ACF and PACF for full series 
p_acf <- ggAcf(births_ts) + ggtitle("ACF of Births")
ggsave("outputs/plots/acf_births.png", plot = p_acf, width = 7, height = 4)

p_pacf <- ggPacf(births_ts) + ggtitle("PACF of Births")
ggsave("outputs/plots/pacf_births.png", plot = p_pacf, width = 7, height = 4)

# 5. Train-test split 

n <- length(births_ts)
h <- 10

births_train <- window(births_ts, end = time(births_ts)[n - h])
births_test  <- window(births_ts, start = time(births_ts)[n - h + 1])

# Training set plot 
p_train <- autoplot(births_train) +
  ggtitle("Training Set – Births in England & Wales") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/train_series.png", plot = p_train, width = 7, height = 4)

# 6. Baseline models 

fit_naive <- naive(births_train, h = length(births_test))
fit_mean  <- meanf(births_train, h = length(births_test))
fit_drift <- rwf(births_train, drift = TRUE, h = length(births_test))

acc_naive <- accuracy(fit_naive, births_test)
acc_mean  <- accuracy(fit_mean, births_test)
acc_drift <- accuracy(fit_drift, births_test)

write.csv(acc_naive, "outputs/accuracy/acc_naive.csv")
write.csv(acc_mean,  "outputs/accuracy/acc_mean.csv")
write.csv(acc_drift, "outputs/accuracy/acc_drift.csv")

# Naïve model plot 
p_naive <- autoplot(fit_naive) +
  autolayer(births_test, series = "Test data") +
  ggtitle("Naïve Forecast – Births") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/naive_forecast.png", plot = p_naive, width = 7, height = 4)

# Mean model plot
p_mean <- autoplot(fit_mean) +
  autolayer(births_test, series = "Test data") +
  ggtitle("Mean Forecast – Births") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/mean_forecast.png", plot = p_mean, width = 7, height = 4)

# Drift model plot 
p_drift <- autoplot(fit_drift) +
  autolayer(births_test, series = "Test data") +
  ggtitle("Random Walk with Drift Forecast – Births") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/drift_forecast.png", plot = p_drift, width = 7, height = 4)

# 7. ARIMA model 

fit_arima <- auto.arima(births_train, seasonal = FALSE)
capture.output(summary(fit_arima),
               file = "outputs/summaries/arima_summary.txt")

# Residual diagnostics 
png("outputs/plots/arima_residuals.png", width = 900, height = 600)
checkresiduals(fit_arima)
dev.off()

# Forecast
fc_arima <- forecast(fit_arima, h = length(births_test))
acc_arima <- accuracy(fc_arima, births_test)
write.csv(acc_arima, "outputs/accuracy/acc_arima.csv")

# ARIMA forecast plot
p_arima <- autoplot(fc_arima) +
  autolayer(births_test, series = "Test data") +
  ggtitle("ARIMA Forecast – Births in England & Wales")
ggsave("outputs/plots/arima_forecast.png", plot = p_arima, width = 7, height = 4)

# 8. ETS model 

fit_ets <- ets(births_train)
capture.output(summary(fit_ets),
               file = "outputs/summaries/ets_summary.txt")

png("outputs/plots/ets_residuals.png", width = 900, height = 600)
checkresiduals(fit_ets)
dev.off()

fc_ets <- forecast(fit_ets, h = length(births_test))
acc_ets <- accuracy(fc_ets, births_test)
write.csv(acc_ets, "outputs/accuracy/acc_ets.csv")

p_ets <- autoplot(fc_ets) +
  autolayer(births_test, series = "Test data") +
  ggtitle("ETS Forecast – Births in England & Wales")
ggsave("outputs/plots/ets_forecast.png", plot = p_ets, width = 7, height = 4)

# 9. Comparing the models 
acc_naive
acc_mean
acc_drift
acc_arima
acc_ets


# 10. Final model on full data 

best_model <- auto.arima(births_ts, seasonal = FALSE)
capture.output(summary(best_model),
               file = "outputs/summaries/best_model_summary.txt")

fc_final <- forecast(best_model, h = 10)

p_final <- autoplot(fc_final) +
  ggtitle("Final 10-Year Forecast – Births in England & Wales") +
  xlab("Year") + ylab("Number of live births")
ggsave("outputs/plots/final_forecast.png",
       plot = p_final, width = 7, height = 4)

write.csv(data.frame(Year = time(fc_final$mean),
                     Forecast = as.numeric(fc_final$mean)),
          "outputs/data/final_forecast_values.csv",
          row.names = FALSE)

# For reference 
names(birth_raw)