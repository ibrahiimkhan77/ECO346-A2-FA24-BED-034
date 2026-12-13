# ECO346 Assignment 2 (Fall 2026) - FA24-BED-034
# Focus country: Mongolia (MNG). Comparison set: BGR, ECU, PRT, AGO, plus PAK.
#
# How to run: open RStudio, set the working directory to the repository root
# (Session > Set Working Directory), then run  source("code/analysis.R")
# Figures are written to figures/ as SVG. Key numbers are printed at the end.
#
# First time only:
# install.packages(c("tidyverse", "ggrepel", "svglite", "mFilter", "patchwork"))

library(tidyverse)
library(ggrepel)
library(svglite)
library(mFilter)
library(patchwork)

dir.create("figures", showWarnings = FALSE)

# ---------------------------------------------------------------------------
# 0. Data (read straight from the course repository) and settings
# ---------------------------------------------------------------------------
base_url <- "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/"
wdi  <- read_csv(paste0(base_url, "wdi_multi.csv"), show_col_types = FALSE)
ctry <- read_csv(paste0(base_url, "countries.csv"), show_col_types = FALSE)
mpd  <- read_csv(paste0(base_url, "mpd2023.csv"),   show_col_types = FALSE)

focus  <- "MNG"
my_iso <- c("MNG", "BGR", "ECU", "PRT", "AGO", "PAK")

indicators <- c("gdppc_ppp", "life_exp", "u5mr", "ter_gross",
                "internet", "lfp_female", "fertility", "urban")

country_name <- setNames(ctry$country, ctry$iso3)

# One colour per country (colour-blind safe); Pakistan in black as the benchmark.
my_colors <- c(MNG = "#D55E00", BGR = "#0072B2", ECU = "#009E73",
               PRT = "#CC79A7", AGO = "#E69F00", PAK = "#000000")
my_colors_named <- setNames(my_colors, unname(country_name[names(my_colors)]))

# ---------------------------------------------------------------------------
# 1. Cross-section: latest value in 2019-2024, per indicator, per country
# ---------------------------------------------------------------------------
latest <- wdi %>%
  filter(year >= 2019, year <= 2024) %>%
  select(iso3, year, all_of(indicators)) %>%
  pivot_longer(all_of(indicators), names_to = "indicator", values_to = "value") %>%
  filter(!is.na(value)) %>%
  group_by(iso3, indicator) %>%
  filter(year == max(year)) %>%          # latest non-missing year for THIS indicator
  ungroup() %>%
  select(-year) %>%
  pivot_wider(names_from = indicator, values_from = value) %>%
  drop_na(all_of(indicators))            # keep countries with all eight values

cat("Cross-section countries:", nrow(latest), "(must be 137)\n")
stopifnot(nrow(latest) == 137)

# ---------------------------------------------------------------------------
# Q1. Goalpost scores and three indices
# ---------------------------------------------------------------------------
score <- function(x, lo, hi) {
  pmin(pmax((x - lo) / (hi - lo), 0), 1)   # (x - min) / (max - min), cut at 0 and 1
}

scores <- latest %>%
  mutate(
    s_gdp  = score(log(gdppc_ppp), log(100), log(75000)),
    s_life = score(life_exp, 20, 85),
    s_u5   = score(u5mr, 200, 0),          # reversed: min = 200, max = 0
    s_ter  = score(ter_gross, 0, 100),
    s_int  = score(internet, 0, 100),
    s_lfp  = score(lfp_female, 0, 100)
  ) %>%
  rowwise() %>%
  mutate(
    I1 = mean(c(s_gdp, s_life, s_u5, s_ter, s_int)),
    I2 = exp(mean(log(c(s_gdp, s_life, s_u5, s_ter, s_int)))),   # geometric mean
    I3 = mean(c(s_gdp, s_life, s_u5, s_ter, s_int, s_lfp))
  ) %>%
  ungroup() %>%
  mutate(
    rank_I1 = rank(-I1, ties.method = "min"),   # rank 1 = highest
    rank_I2 = rank(-I2, ties.method = "min"),
    rank_I3 = rank(-I3, ties.method = "min")
  )

my_ranks <- scores %>%
  filter(iso3 %in% my_iso) %>%
  select(iso3, I1, I2, I3, rank_I1, rank_I2, rank_I3)
print(my_ranks)

# ---- Figure 1: slopegraph of world ranks ----
rank_long <- my_ranks %>%
  select(iso3, rank_I1, rank_I2, rank_I3) %>%
  pivot_longer(starts_with("rank_"), names_to = "index", values_to = "rank") %>%
  mutate(
    index   = factor(str_remove(index, "rank_"), levels = c("I1", "I2", "I3")),
    country = unname(country_name[iso3]),
    label   = paste0(country, " (", rank, ")")
  )

fig1 <- ggplot(rank_long, aes(x = index, y = rank, group = country, colour = country)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 3) +
  geom_text_repel(data = filter(rank_long, index == "I1"), aes(label = label),
                  hjust = 1, nudge_x = -0.15, direction = "y",
                  segment.color = NA, show.legend = FALSE) +
  geom_text_repel(data = filter(rank_long, index == "I3"), aes(label = label),
                  hjust = 0, nudge_x = 0.15, direction = "y",
                  segment.color = NA, show.legend = FALSE) +
  scale_y_reverse() +
  scale_x_discrete(expand = expansion(add = c(1.3, 1.3))) +
  scale_colour_manual(values = my_colors_named, guide = "none") +
  labs(title = "World rank of six countries under three indices",
       subtitle = "Rank 1 = highest, out of 137 countries",
       x = NULL, y = "World rank") +
  theme_minimal(base_size = 12)

ggsave("figures/fig1_slopegraph.svg", fig1, width = 8, height = 6)

# ---------------------------------------------------------------------------
# Q2. Rank correlations among the eight indicators
# ---------------------------------------------------------------------------
corr_data <- latest %>%
  mutate(log_gdppc = log(gdppc_ppp)) %>%
  select(log_gdppc, life_exp, u5mr, ter_gross, internet, lfp_female, fertility, urban)

cm <- cor(corr_data, method = "spearman")

# Reorder rows and columns by hierarchical clustering (distance = 1 - rho)
ord <- hclust(as.dist(1 - cm))$order
cm_ord <- cm[ord, ord]

cm_long <- as.data.frame(as.table(cm_ord)) %>%
  rename(row = Var1, col = Var2, rho = Freq) %>%
  mutate(row = factor(row, levels = rev(rownames(cm_ord))),
         col = factor(col, levels = rownames(cm_ord)))

# ---- Figure 2a: heatmap, diverging palette centred on zero ----
fig2a <- ggplot(cm_long, aes(x = col, y = row, fill = rho)) +
  geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%.2f", rho)), size = 3) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B",
                       midpoint = 0, limits = c(-1, 1), name = "Spearman rho") +
  coord_fixed() +
  labs(title = "Rank correlations among the eight indicators (137 countries)",
       x = NULL, y = NULL) +
  theme_minimal(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        panel.grid = element_blank())

ggsave("figures/fig2a_heatmap.svg", fig2a, width = 8, height = 7)

# Average absolute correlation of each indicator with the other seven.
# The smallest value is your "least correlated" candidate.
avg_abs_rho <- sapply(seq_len(ncol(cm)), function(i) mean(abs(cm[i, -i])))
names(avg_abs_rho) <- colnames(cm)
cat("\nMean |rho| with the other indicators (smallest = least correlated):\n")
print(round(sort(avg_abs_rho), 3))

# ---- Figure 2b: profiles as small multiples ----
profile_labels <- c(s_gdp = "GDP pc (log)", s_life = "Life expectancy",
                    s_u5 = "Child survival (u5mr reversed)", s_ter = "Tertiary enrolment",
                    s_int = "Internet use", s_lfp = "Women's LFP")

profile <- scores %>%
  filter(iso3 %in% my_iso) %>%
  select(iso3, starts_with("s_")) %>%
  pivot_longer(starts_with("s_"), names_to = "indicator", values_to = "score") %>%
  mutate(
    country   = factor(unname(country_name[iso3]), levels = unname(country_name[my_iso])),
    indicator = factor(unname(profile_labels[indicator]), levels = unname(profile_labels))
  )

fig2b <- ggplot(profile, aes(x = indicator, y = score, fill = country)) +
  geom_col(width = 0.7) +
  facet_wrap(~ country, ncol = 3) +
  coord_flip(ylim = c(0, 1)) +
  scale_x_discrete(limits = rev) +
  scale_fill_manual(values = my_colors_named, guide = "none") +
  labs(title = "Goalpost scores (0-1) for the six countries",
       x = NULL, y = "Score") +
  theme_minimal(base_size = 11)

ggsave("figures/fig2b_profiles.svg", fig2b, width = 10, height = 6)

# ---------------------------------------------------------------------------
# 3. Panel: Maddison 1950-2022, complete series only
# ---------------------------------------------------------------------------
panel <- mpd %>%
  filter(year >= 1950, year <= 2022, !is.na(gdppc)) %>%
  group_by(countrycode) %>%
  filter(n_distinct(year) == 73) %>%         # a value in every one of 73 years
  ungroup() %>%
  filter(!countrycode %in% c("RUS", "SUN", "CSK", "YUG"))

cat("\nPanel countries:", n_distinct(panel$countrycode), "(must be 141)\n")
stopifnot(n_distinct(panel$countrycode) == 141)

# ---------------------------------------------------------------------------
# Q3. One country, four views
# ---------------------------------------------------------------------------
base_year <- 1950    # CHOOSE YOUR OWN base year and be ready to justify it

focus_df <- panel %>%
  filter(countrycode == focus) %>%
  arrange(year) %>%
  mutate(
    log_y    = log(gdppc),
    index    = 100 * gdppc / gdppc[year == base_year],
    ma5      = as.numeric(stats::filter(log_y, rep(1 / 5, 5), sides = 2)),   # centred; NA at both ends
    hp_trend = as.numeric(hpfilter(log_y, freq = 100, type = "lambda")$trend)
  )

p3a <- ggplot(focus_df, aes(year, gdppc)) +
  geom_line(linewidth = 0.9, colour = my_colors[["MNG"]]) +
  labs(title = "(a) Level, linear axis", x = NULL, y = "GDP per capita") +
  theme_minimal(base_size = 11)

p3b <- ggplot(focus_df, aes(year, gdppc)) +
  geom_line(linewidth = 0.9, colour = my_colors[["MNG"]]) +
  scale_y_log10() +
  labs(title = "(b) Level, log axis", x = NULL, y = "GDP per capita (log scale)") +
  theme_minimal(base_size = 11)

p3c <- ggplot(focus_df, aes(year, index)) +
  geom_hline(yintercept = 100, linetype = "dashed", colour = "grey50") +
  geom_line(linewidth = 0.9, colour = my_colors[["MNG"]]) +
  labs(title = paste0("(c) Index, ", base_year, " = 100"), x = NULL, y = "Index") +
  theme_minimal(base_size = 11)

p3d_data <- focus_df %>%
  select(year,
         `Log GDP per capita`      = log_y,
         `5-year centred MA`       = ma5,
         `HP trend (lambda = 100)` = hp_trend) %>%
  pivot_longer(-year, names_to = "series", values_to = "value")

p3d <- ggplot(p3d_data, aes(year, value, colour = series, linewidth = series)) +
  geom_line(na.rm = TRUE) +
  scale_colour_manual(values = c("Log GDP per capita" = "grey60",
                                 "5-year centred MA" = "#0072B2",
                                 "HP trend (lambda = 100)" = "#D55E00")) +
  scale_linewidth_manual(values = c("Log GDP per capita" = 0.6,
                                    "5-year centred MA" = 1,
                                    "HP trend (lambda = 100)" = 1)) +
  labs(title = "(d) Log GDP per capita with trends", x = NULL, y = "ln GDP per capita",
       colour = NULL, linewidth = NULL) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "bottom")

fig3 <- (p3a | p3b) / (p3c | p3d) +
  plot_annotation(title = paste0(country_name[[focus]], ": GDP per capita, 1950-2022"))

ggsave("figures/fig3_four_views.svg", fig3, width = 11, height = 8)

growth <- 100 * (log(focus_df$gdppc[focus_df$year == 2022]) -
                 log(focus_df$gdppc[focus_df$year == 1950])) / 72

# ---------------------------------------------------------------------------
# Q4. Six countries among 141 trajectories
# ---------------------------------------------------------------------------
panel_named <- panel %>%
  mutate(country = unname(country_name[countrycode]))

mine_df <- panel_named %>% filter(countrycode %in% my_iso)
end_df  <- mine_df %>% filter(year == 2022)

# ---- Figure 4a: all 141 in grey, six highlighted ----
fig4a <- ggplot() +
  geom_line(data = panel, aes(year, gdppc, group = countrycode),
            colour = "grey82", linewidth = 0.3) +
  geom_line(data = mine_df, aes(year, gdppc, group = country, colour = country),
            linewidth = 1) +
  geom_text_repel(data = end_df, aes(year, gdppc, label = country, colour = country),
                  hjust = 0, nudge_x = 1, direction = "y", xlim = c(2023, NA),
                  segment.size = 0.2, show.legend = FALSE) +
  scale_y_log10(labels = scales::label_comma()) +
  scale_x_continuous(breaks = seq(1950, 2020, 10),
                     expand = expansion(mult = c(0.01, 0.22))) +
  scale_colour_manual(values = my_colors_named, guide = "none") +
  labs(title = "GDP per capita, 141 countries, 1950-2022",
       x = NULL, y = "GDP per capita (log scale)") +
  theme_minimal(base_size = 12)

ggsave("figures/fig4a_trajectories.svg", fig4a, width = 9, height = 6)

# ---- Figure 4b: event time around the doubling year ----
doubling <- mine_df %>%
  group_by(countrycode) %>%
  summarise(gdp_1950 = gdppc[year == 1950],
            doubling_year = min(year[gdppc >= 2 * gdp_1950]),   # first year at least 2x the 1950 value
            .groups = "drop")
print(doubling)

event_df <- mine_df %>%
  left_join(doubling, by = "countrycode") %>%
  group_by(countrycode) %>%
  mutate(t = year - doubling_year,
         index = 100 * gdppc / gdppc[t == 0]) %>%          # 100 at t = 0
  ungroup() %>%
  filter(t >= -10, t <= 25)

event_end <- event_df %>% group_by(country) %>% filter(t == max(t)) %>% ungroup()

# log10 y axis: equal slopes mean equal growth rates. Change to a linear axis if you prefer.
fig4b <- ggplot(event_df, aes(t, index, group = country, colour = country)) +
  geom_hline(yintercept = 100, colour = "grey60", linetype = "dashed") +
  geom_vline(xintercept = 0, colour = "grey60", linetype = "dashed") +
  geom_line(linewidth = 1) +
  geom_text_repel(data = event_end, aes(label = country), hjust = 0, nudge_x = 1,
                  direction = "y", xlim = c(26, NA), segment.size = 0.2,
                  show.legend = FALSE) +
  scale_y_log10() +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.25))) +
  scale_colour_manual(values = my_colors_named, guide = "none") +
  labs(title = "GDP per capita in event time (t = 0 is each country's doubling year)",
       x = "Years relative to doubling year", y = "Index (t = 0 is 100, log scale)") +
  theme_minimal(base_size = 12)

ggsave("figures/fig4b_event_time.svg", fig4b, width = 9, height = 6)

# ---- Figure 4c: sigma convergence ----
sd_by_year <- bind_rows(
  panel %>% filter(countrycode %in% my_iso) %>%
    group_by(year) %>% summarise(sd_log = sd(log(gdppc)), .groups = "drop") %>%
    mutate(group = "My six countries"),
  panel %>%
    group_by(year) %>% summarise(sd_log = sd(log(gdppc)), .groups = "drop") %>%
    mutate(group = "All 141 countries")
)

fig4c <- ggplot(sd_by_year, aes(year, sd_log, colour = group)) +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = c("My six countries" = "#D55E00",
                                 "All 141 countries" = "grey40"), name = NULL) +
  labs(title = "Sigma convergence: dispersion of log GDP per capita",
       x = NULL, y = "Standard deviation of log GDP per capita") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

ggsave("figures/fig4c_sigma.svg", fig4c, width = 8, height = 5)

# ---------------------------------------------------------------------------
# Numbers for the README and the Google Form
# ---------------------------------------------------------------------------
sd_pop <- function(x) sqrt(mean((x - mean(x))^2))   # population version (divides by n)

six_1950 <- log(mine_df$gdppc[mine_df$year == 1950])
six_2022 <- log(mine_df$gdppc[mine_df$year == 2022])

cat("\n================ NUMBERS TO REPORT ================\n")
cat("Q1  Focus country ranks  I1:", my_ranks$rank_I1[my_ranks$iso3 == focus],
    " I2:", my_ranks$rank_I2[my_ranks$iso3 == focus],
    " I3:", my_ranks$rank_I3[my_ranks$iso3 == focus], "\n")
cat("Q2  Least correlated indicator: see the mean |rho| table above\n")
cat("Q3  Base year:", base_year, "\n")
cat("Q3  Average annual growth 1950-2022:", sprintf("%.2f", growth), "\n")
cat("Q4  Doubling year of focus country:", doubling$doubling_year[doubling$countrycode == focus], "\n")
cat("Q4  SD of log GDPpc, six countries, sample SD (n-1):  1950 =", sprintf("%.2f", sd(six_1950)),
    " 2022 =", sprintf("%.2f", sd(six_2022)), "\n")
cat("Q4  SD of log GDPpc, six countries, population SD (n): 1950 =", sprintf("%.2f", sd_pop(six_1950)),
    " 2022 =", sprintf("%.2f", sd_pop(six_2022)), "\n")