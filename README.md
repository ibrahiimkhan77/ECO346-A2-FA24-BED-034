\# ECO346-A2-FA24-BED-034
# Ibrahim Khan Asif
===

# 

# Focus country: Mongolia (MNG). Six countries: MNG, BGR, ECU, PRT, AGO, PAK.

# 

# \## Question 1

# 

# !\[Figure 1](figures/fig1\_slopegraph.svg)

# 

# \*\*Mongolia's world ranks:\*\* I1 = 65, I2 = 60, I3 = 65

# 

# Changing the indicators moved my countries' ranks more than changing the formula: the average shift was 4.0 places from I1 to I3, against 2.3 from I1 to I2. The first five indicators are strongly correlated (absolute rank correlations of 0.72 to 0.88), so a country that does well on one usually does well on the others, and arithmetic and geometric means order countries similarly. Women's labour force participation is almost uncorrelated with the rest, so adding it brings new information: Pakistan falls from 116 to 128, while Angola rises from 121 to 115. A reader of a single league table should not conclude that it is the definitive ordering of development. Ranks depend on which indicators the builder chose, and small rank gaps may reflect trivial differences in scores.

# 

# \## Question 2

# 

# !\[Figure 2a](figures/fig2a\_heatmap.svg)

# 

# !\[Figure 2b](figures/fig2b\_profiles.svg)

# 

# \*\*Least correlated indicator:\*\* women's labour force participation (lfp\_female)

# 

# (i) Women's labour force participation is least correlated with the others (mean absolute rank correlation 0.04). An index including it adds a separate dimension that can reorder countries. Higher participation is not automatically better development, since it can reflect economic necessity as well as opportunity.

# 

# (ii) Mongolia departs from the pattern. Tertiary enrolment usually moves with income and life expectancy (0.76 and 0.77), yet Mongolia is around the 67th percentile for enrolment but only the 42nd for income and 31st for life expectancy. Its tertiary score (0.69) matches Bulgaria's (0.70) despite about half the income.

# 

# (iii) I chose small multiples. They make each country's whole profile easy to read without overlapping lines, but make it harder to compare countries on one indicator, because the eye must move between panels.

# 

# \## Question 3

# 

# !\[Figure 3](figures/fig3\_four\_views.svg)

# 

# \*\*Base year:\*\* 1950. \*\*Average annual growth, 1950-2022:\*\* 4.15%

# 

# (i) The log axis gives the truer picture. Growth compounds, so the linear axis makes the early decades look almost flat and the recent boom look like nearly all the growth. On a log axis, equal slopes mean equal growth rates, showing steady growth to the late 1980s, a sharp fall in the early 1990s, then recovery and rapid growth into the 2010s.

# 

# (ii) I chose 1950, the first year, so each value reads as a multiple of the starting level: the index reaches about 1,990 in 2022, roughly twenty times. A 1990 base would highlight the transition instead (87 in 1992, 633 in 2022). The curve's shape would not change, only the comparison the reader notices.

# 

# (iii) The centred moving average stops in 2020 because it needs two future years, and is nearly flat over 2018-2020. The HP trend runs to 2022 and keeps rising, above actual GDP in 2020-2022: it penalises changes in slope, so at the endpoint it carries earlier growth through the COVID shock.

# 

# \## Question 4

# 

# !\[Figure 4a](figures/fig4a\_trajectories.svg)

# 

# !\[Figure 4b](figures/fig4b\_event\_time.svg)

# 

# !\[Figure 4c](figures/fig4c\_sigma.svg)

# 

# \*\*Mongolia's doubling year:\*\* 1975. \*\*SD of log GDP per capita, six countries:\*\* 0.64 (1950), 0.66 (2022)

# 

# (i) Over the whole period my six countries neither clearly converged nor diverged (0.64 to 0.66). In between, they spread apart until 1993 (peak 1.05), converged sharply until 2014 (0.55), then widened again. The world as a whole diverged, from 0.94 to 1.27.

# 

# (ii) Figure 4b lines countries up at their doubling year, so their paths before and after are comparable. Portugal kept growing (260 after 25 years), Ecuador largely stagnated (121), and Angola, which doubled only in 2005, surged and then fell back.

# 

# (iii) Six assigned countries are not a representative sample, and one country can change the result: dropping Pakistan turns slight divergence into slight convergence (0.65 to 0.61).

