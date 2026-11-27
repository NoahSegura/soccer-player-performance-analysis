
# SOCCER PLAYER PERFORMANCE ANALYSIS
# Phase 2: Prepare

# Load packages
library(tidyverse)
library(ISAR)
library(janitor)
library(skimr)

# Import 2023-2024 Premier League player data
data("epl_player_stats_2024")

# Create working dataset
soccer_data <- epl_player_stats_2024

# Preview first 6 rows
head(soccer_data)

# Check dataset dimensions
dim(soccer_data)

# Display column names
colnames(soccer_data)

# Examine data structure
str(soccer_data)

# Generate statistical summary
skim(soccer_data)

# ==========================================
# PHASE 3: PROCESS - DATA CLEANING
# ==========================================

# 1. Check for duplicate records
sum(duplicated(soccer_data))

# 2. Identify players appearing more than once
soccer_data %>%
  count(player, sort = TRUE) %>%
  filter(n > 1)

# 3. Check missing values in every column
colSums(is.na(soccer_data))

# 4. Check player age data type
class(soccer_data$age)

# 5. Convert age into numeric format
soccer_data <- soccer_data %>%
  mutate(age = as.numeric(age))

# 6. Confirm the age conversion
class(soccer_data$age)

# 7. Check for unrealistic values
summary(soccer_data$age)
summary(soccer_data$min)
summary(soccer_data$goals)
summary(soccer_data$assists)

# ==========================================
# PHASE 3: PROCESS - CREATE CLEAN DATASET
# ==========================================

# Keep players who played at least 450 minutes
soccer_clean <- soccer_data %>%
  filter(min >= 450)

# Check how many players remain
dim(soccer_clean)

# Check the minimum minutes in the cleaned dataset
summary(soccer_clean$min)

# Preview the cleaned dataset
head(soccer_clean)

# Confirm there are no missing values
colSums(is.na(soccer_clean))

# ==========================================
# PHASE 4: ANALYZE - ATTACKING PERFORMANCE
# ==========================================

# 1. Find the top 15 players in goals and assists per 90
top_attacking_players <- soccer_clean %>%
  arrange(desc(goals_assists_p90)) %>%
  select(player, squad, pos, min, goals, assists,
         goals_assists, goals_assists_p90) %>%
  head(15)

# Display the top 15 players
top_attacking_players

# 2. Calculate average attacking output by position
position_analysis <- soccer_clean %>%
  group_by(pos) %>%
  summarise(
    player_count = n(),
    avg_goals_p90 = mean(goals_p90),
    avg_assists_p90 = mean(assists_p90),
    avg_goal_contributions_p90 = mean(goals_assists_p90)
  ) %>%
  arrange(desc(avg_goal_contributions_p90))

# Display position analysis
position_analysis

# 3. Identify the top players in expected goals and assists
top_expected_output <- soccer_clean %>%
  arrange(desc(xG_xA_p90)) %>%
  select(player, squad, pos, min, xG_p90, xA_p90, xG_xA_p90) %>%
  head(15)

# Display top expected attacking output
top_expected_output

# ==========================================
# PHASE 5: VISUALIZE - ATTACKING PERFORMANCE
# ==========================================

# Chart 1: Top 15 players by goal contributions per 90

ggplot(top_attacking_players,
       aes(x = reorder(player, goals_assists_p90),
           y = goals_assists_p90)) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Top 15 Premier League Attacking Players",
    subtitle = "Goal Contributions per 90 Minutes, 2023-24",
    x = "Player",
    y = "Goals + Assists per 90"
  ) +
  theme_minimal()

# Chart 2: Expected Goals vs. Actual Goals

ggplot(soccer_clean,
       aes(x = xG, y = goals)) +
  geom_point(alpha = 0.7) +
  geom_abline(slope = 1, intercept = 0,
              linetype = "dashed") +
  labs(
    title = "Expected Goals vs. Actual Goals",
    subtitle = "Premier League Players, 2023-24",
    x = "Expected Goals (xG)",
    y = "Actual Goals"
  ) +
  theme_minimal()

# Chart 3: Progressive Carries vs. Goal Contributions

ggplot(soccer_clean,
       aes(x = prg_carry, y = goals_assists_p90)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = "Progressive Carries vs. Attacking Output",
    subtitle = "Premier League Players, 2023-24",
    x = "Progressive Carries",
    y = "Goal Contributions per 90"
  ) +
  theme_minimal()

# ==========================================
# PHASE 6: ANALYZE - CORRELATION ANALYSIS
# ==========================================

# 1. Convert progressive actions into per-90 statistics

soccer_analysis <- soccer_clean %>%
  mutate(
    prg_carry_p90 = prg_carry / min * 90,
    prg_pass_p90 = prg_pass / min * 90,
    prg_reception_p90 = prg_reception / min * 90
  )

# 2. Calculate correlations with goal contributions per 90

correlation_results <- soccer_analysis %>%
  select(
    goals_assists_p90,
    xG_p90,
    xA_p90,
    xG_xA_p90,
    prg_carry_p90,
    prg_pass_p90,
    prg_reception_p90
  ) %>%
  cor(method = "spearman", use = "complete.obs") %>%
  .["goals_assists_p90", ]

# 3. Remove the correlation of the target with itself

correlation_table <- tibble(
  indicator = names(correlation_results),
  correlation = as.numeric(correlation_results)
) %>%
  filter(indicator != "goals_assists_p90") %>%
  arrange(desc(abs(correlation)))

# 4. Display the results

correlation_table
# ==========================================
# PHASE 7: VISUALIZE - CORRELATION RESULTS
# ==========================================

ggplot(correlation_table,
       aes(x = reorder(indicator, correlation),
           y = correlation)) +
  geom_col() +
  geom_text(
    aes(label = round(correlation, 3)),
    hjust = -0.2
  ) +
  coord_flip() +
  labs(
    title = "Scouting Indicators and Attacking Performance",
    subtitle = "Spearman Correlation with Goal Contributions per 90",
    x = "Performance Indicator",
    y = "Correlation"
  ) +
  ylim(0, 1) +
  theme_minimal()

# ==========================================
# PHASE 8: PLAYER SCOUTING - OUTPUT DIFFERENCE
# ==========================================

# 1. Calculate the difference between actual and expected output

player_output_analysis <- soccer_clean %>%
  mutate(
    output_difference = goals_assists_p90 - xG_xA_p90
  )

# 2. Find the 10 players exceeding expected output

top_overperformers <- player_output_analysis %>%
  arrange(desc(output_difference)) %>%
  select(player, squad, pos, min,
         goals_assists_p90, xG_xA_p90,
         output_difference) %>%
  head(10)

top_overperformers

# 3. Find the 10 players below expected output

top_underperformers <- player_output_analysis %>%
  arrange(output_difference) %>%
  select(player, squad, pos, min,
         goals_assists_p90, xG_xA_p90,
         output_difference) %>%
  head(10)

top_underperformers

# ==========================================
# PHASE 8B: SEPARATE FINISHING AND CREATIVITY
# ==========================================

# 1. Calculate separate performance differences

player_skill_analysis <- soccer_clean %>%
  mutate(
    finishing_difference = goals_p90 - xG_p90,
    assisting_difference = assists_p90 - xA_p90
  )

# 2. Top 10 players outperforming their xG

top_finishers <- player_skill_analysis %>%
  arrange(desc(finishing_difference)) %>%
  select(player, squad, min, goals_p90,
         xG_p90, finishing_difference) %>%
  head(10)

top_finishers

# 3. Top 10 players outperforming their xA

top_creators <- player_skill_analysis %>%
  arrange(desc(assisting_difference)) %>%
  select(player, squad, min, assists_p90,
         xA_p90, assisting_difference) %>%
  head(10)

top_creators

# ==========================================
# PHASE 9: EXPORT PROJECT RESULTS
# ==========================================

# Create a folder for project results
dir.create("results", showWarnings = FALSE)

# Export analysis tables as CSV files
write.csv(top_attacking_players,
          "results/top_attacking_players.csv",
          row.names = FALSE)

write.csv(position_analysis,
          "results/position_analysis.csv",
          row.names = FALSE)

write.csv(correlation_table,
          "results/correlation_results.csv",
          row.names = FALSE)

write.csv(top_finishers,
          "results/top_finishers.csv",
          row.names = FALSE)

write.csv(top_creators,
          "results/top_creators.csv",
          row.names = FALSE)

write.csv(top_overperformers,
          "results/top_overperformers.csv",
          row.names = FALSE)

write.csv(top_underperformers,
          "results/top_underperformers.csv",
          row.names = FALSE)

# Save the cleaned dataset
write.csv(soccer_clean,
          "results/cleaned_soccer_data.csv",
          row.names = FALSE)
dir.create("visualizations", showWarnings = FALSE)
ggplot(top_attacking_players,
       aes(x = reorder(player, goals_assists_p90),
           y = goals_assists_p90)) +
  geom_col() +
  coord_flip() +
  labs(
    title = "Top 15 Premier League Attacking Players",
    subtitle = "Goal Contributions per 90 Minutes, 2023-24",
    x = "Player",
    y = "Goals + Assists per 90"
  ) +
  theme_minimal()

ggsave("visualizations/top_attacking_players.png",
       plot = last_plot(), width = 10, height = 7)
ggplot(soccer_clean, aes(x = xG, y = goals)) +
  geom_point(alpha = 0.7) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed") +
  labs(
    title = "Expected Goals vs. Actual Goals",
    subtitle = "Premier League Players, 2023-24",
    x = "Expected Goals (xG)",
    y = "Actual Goals"
  ) +
  theme_minimal()

ggsave("visualizations/expected_vs_actual_goals.png",
       plot = last_plot(), width = 10, height = 7)
ggplot(soccer_clean,
       aes(x = prg_carry, y = goals_assists_p90)) +
  geom_point(alpha = 0.7) +
  geom_smooth(method = "lm", se = TRUE) +
  labs(
    title = "Progressive Carries vs. Attacking Output",
    subtitle = "Premier League Players, 2023-24",
    x = "Progressive Carries",
    y = "Goal Contributions per 90"
  ) +
  theme_minimal()

ggsave("visualizations/progressive_carries_vs_output.png",
       plot = last_plot(), width = 10, height = 7)
ggplot(correlation_table,
       aes(x = reorder(indicator, correlation),
           y = correlation)) +
  geom_col() +
  geom_text(aes(label = round(correlation, 3)), hjust = -0.2) +
  coord_flip() +
  labs(
    title = "Scouting Indicators and Attacking Performance",
    subtitle = "Spearman Correlation with Goal Contributions per 90",
    x = "Performance Indicator",
    y = "Correlation"
  ) +
  ylim(0, 1) +
  theme_minimal()

ggsave("visualizations/scouting_indicators_correlation.png",
       plot = last_plot(), width = 10, height = 7)
