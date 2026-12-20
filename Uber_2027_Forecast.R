# Uber trips in New York City: 2027 forecast
# Same method as the Python notebook. Runs on its own; no data files needed.
# First time only: install.packages("ggplot2")
library(ggplot2)

band <- 0.06   # width of the low/high range: the rule's worst yearly miss was 5.8%

# Uber trips per day, Jan 2022 to Oct 2026 (NYC TLC trip records)
uber <- c(
  349237, 408604, 423751, 433699, 429853, 434995,
  405668, 403248, 430077, 454932, 432267, 451868,
  438069, 474319, 469463, 466614, 460575, 460400,
  442963, 423973, 477054, 463729, 459626, 460440,
  465573, 496873, 503935, 490140, 501234, 505268,
  462218, 455077, 487378, 488558, 504231, 513920,
  495370, 514987, 469264, 478684, 485125, 472245,
  456187, 437366, 468235, 499038, 496949, 515282,
  491795, 505963, 514715, 512629, 495317, 508591,
  490819, 477421, 513752, 524942)
days_in <- function(i) {            # days in month i, where 1 = Jan 2022
  first <- as.Date(sprintf("%d-%02d-01", 2022 + (i - 1) %/% 12, (i - 1) %% 12 + 1))
  nxt   <- as.Date(sprintf("%d-%02d-01", 2022 + i %/% 12, i %% 12 + 1))
  as.numeric(nxt - first)
}

growth12 <- function(s) sum(tail(s, 12)) / sum(head(tail(s, 24), 12)) - 1
last_year_plus <- function(s, g, h = 14) {
  i <- 0:(h - 1)
  tail(s, 12)[i %% 12 + 1] * (1 + g) ^ (i %/% 12 + 1)
}

# Test the four simple rules on past months, 14 months ahead, from 21 starting points
rules <- list("Same as last year"       = function(s) 0,
              "Last year + 3%"          = function(s) 0.03,
              "Recent growth continues" = growth12,
              "Half of recent growth"   = function(s) growth12(s) / 2)
test <- t(sapply(rules, function(rule) {
  res <- sapply(24:(length(uber) - 14), function(end) {
    s <- uber[1:end]; idx <- end + 1:14
    actual <- uber[idx]; pred <- last_year_plus(s, rule(s)); d <- days_in(idx)
    keep <- 3:14
    c(mean(abs(pred / actual - 1)),
      abs(sum((pred * d)[keep]) / sum((actual * d)[keep]) - 1))
  })
  100 * c(monthly = mean(res[1, ]), yearly = mean(res[2, ]), worst_year = max(res[2, ]))
}))
print(round(test, 1))

# Forecast Nov 2026 to Dec 2027
g    <- growth12(uber) / 2
pred <- last_year_plus(uber, g)
y26  <- c(uber[49:58], pred[1:2])   # Nov and Dec 2026 are estimated
days <- days_in(61:72)

fc <- data.frame(Month = factor(month.abb, levels = month.abb),
                 Trips2026 = round(y26), Forecast = pred[3:14])
fc$Low   <- round(fc$Forecast * (1 - band))
fc$High  <- round(fc$Forecast * (1 + band))
fc$Total <- round(fc$Forecast * days)
fc$Forecast <- round(fc$Forecast)

print(fc, row.names = FALSE)
cat(sprintf("\nGrowth, last 12 months: %.1f%%. Half of it: %.1f%%\n", 200 * g, 100 * g))
cat(sprintf("2026 total (Nov-Dec estimated): %.1f million\n", sum(fc$Trips2026 * days) / 1e6))
cat(sprintf("2027 forecast: %.1f million\n", sum(fc$Total) / 1e6))
cat(sprintf("Range: %.0f to %.0f million\n",
            sum(fc$Low * days) / 1e6, sum(fc$High * days) / 1e6))

p <- ggplot(fc, aes(Month, group = 1)) +
  geom_ribbon(aes(ymin = Low / 1000, ymax = High / 1000, fill = "2027 range"), alpha = 0.18) +
  geom_line(aes(y = Trips2026 / 1000, colour = "2026 (Nov-Dec estimated)"), linewidth = 0.9, linetype = "dashed") +
  geom_line(aes(y = Forecast / 1000, colour = "2027 forecast"), linewidth = 0.9) +
  geom_point(aes(y = Forecast / 1000, colour = "2027 forecast"), size = 2.5) +
  scale_colour_manual(values = c("2027 forecast" = "#2a78d6", "2026 (Nov-Dec estimated)" = "#8a8984")) +
  scale_fill_manual(values = c("2027 range" = "#2a78d6")) +
  labs(title = "Uber trips per day in New York City, 2027 forecast",
       x = NULL, y = "Thousand trips per day", colour = NULL, fill = NULL) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top", panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(), plot.title = element_text(face = "bold"))

print(p)
ggsave("uber_forecast_2027_R.png", p, width = 10, height = 5.5, dpi = 120, bg = "white")
