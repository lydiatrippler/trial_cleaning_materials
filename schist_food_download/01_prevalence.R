# ==========================================================
# Script:   papers/01_epidemiology/01_prevalence.R
# Purpose:  ___
# Author:   [your name]        Date: 2026-12-03
# Needs:    ___
# Creates:  ___
# Run:      on its own, from a clean session (Restart R, then Source).
#           Reads processed data only: never raw data, never writes upstream.
# ==========================================================

# 00 SETUP ----
source(here::here("R", "00_setup.R"))   # packages and folder paths

# 01 SETTINGS ----
# This paper's own output folders: outputs stay with the paper that made them.
dir_paper   <- here("papers", "01_epidemiology")
dir_tables  <- file.path(dir_paper, "output", "tables")
dir_figures <- file.path(dir_paper, "output", "figures")

# Analytical decisions, set once here. Every change goes in docs/decision_log.md.
min_age <- 6   # include children aged 6 and over (all registered children)

# 02 IMPORT ----
kk_clean <- read_csv(file.path(___, "kk_clean.csv"),   # which folder?
                     col_types = cols(unique_id = "c", community_code = "c",
                                      household = "c", child = "c", sex = "c"))
cat("Loaded", nrow(kk_clean), "children from data/processed/kk_clean.csv\n")

# 03 ANALYSIS DATASET ----
eda <- kk_clean %>%
  filter(___) %>%   # use the setting from section 01
  mutate(village = recode(community_code,
                          "01" = "Village A", "02" = "Village B", "03" = "Village C"),
         # derived infection status: positive = at least one egg counted
         sm_positive = sm > 0,
         al_positive = al > 0,
         tt_positive = tt > 0)
cat("Analysis dataset:", nrow(eda), "children aged", min_age, "and over\n")

# 04 TABLE ----
tab01 <- eda %>%
  pivot_longer(c(sm_positive, al_positive, tt_positive),
               names_to = "species", values_to = "positive") %>%
  mutate(species = sub("_positive", "", species)) %>%
  group_by(village, species) %>%
  summarise(n_children     = n(),
            n_positive     = sum(positive),
            prevalence_pct = round(100 * n_positive / n_children, 1),
            .groups = "drop")

dir.create(dir_tables, recursive = TRUE, showWarnings = FALSE)
write_csv(tab01, file.path(dir_tables, "___"))   # a descriptive file name

# 05 FIGURE ----
species_labels <- c(sm = expression(italic("S. mansoni")),
                    al = expression(italic("A. lumbricoides")),
                    tt = expression(italic("T. trichiura")))

fig01 <- ggplot(mutate(tab01, species = factor(species, levels = c("sm", "al", "tt"))),
                aes(x = village, y = prevalence_pct, fill = species)) +
  geom_col(position = "dodge") +
  scale_fill_discrete(labels = species_labels, breaks = names(species_labels)) +
  labs(x = NULL, y = "Children positive (%)", fill = "Species") +
  theme_minimal() +
  theme(legend.text = element_text(hjust = 0))

dir.create(dir_figures, recursive = TRUE, showWarnings = FALSE)
ggsave(file.path(___, "___"),   # which folder, which name?
       fig01, width = 7, height = 4.5, dpi = 300)

cat("Saved tab01 and fig01 to papers/01_epidemiology/output/\n")
