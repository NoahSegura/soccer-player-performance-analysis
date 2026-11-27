![Soccer Analytics Banner](project-banner.png)
Soccer Player Performance & Scouting Analytics

Project Overview

This project analyzes 2023–2024 English Premier League player statistics to identify performance indicators associated with attacking production. The goal is to explore how soccer clubs can use data analytics to evaluate players, identify potential recruitment targets, and make more informed scouting decisions.

Business Question

Which statistical performance indicators best distinguish highly productive attacking soccer players, and how can clubs use these indicators to improve player recruitment?

Stakeholders

The primary stakeholders for this analysis are professional soccer club recruitment departments, scouting analysts, sporting directors, and coaching staff. These individuals can use the findings to compare attacking players, identify potential recruitment targets, and evaluate player performance beyond traditional statistics.

ROCCC

Reliable: Data comes from FBref and is accessed through the ISAR R package.
Original: The data is collected from an existing football statistics source, not personally collected.
Comprehensive: Includes player statistics such as goals, assists, expected goals, expected assists, and progressive actions, but does not capture every aspect of performance.
Current: Covers the 2023–24 season, so it is not the most recent season.
Cited: Include your FBref, ISAR package, and ISAR GitHub source links.

Dataset

League: English Premier League

Season: 2023–2024

Original records: 580 player-club records

Analyzed records: 404 player-club records

Source: FBref, accessed through the R package ISAR

Tools & Technologies

R

RStudio / Posit Cloud

Tidyverse

Janitor

Skimr

ggplot2

Data Preparation

The dataset was inspected for missing values, duplicate records, and incorrect data types. Player ages were converted to numeric values.

To make performance comparisons more meaningful, players with fewer than 450 minutes played were excluded. This reduced the dataset from 580 to 404 player-club records.

Performance indicators were also converted into per-90-minute statistics where appropriate.

Analysis Performed

Ranked the top 15 attacking players by goals and assists per 90 minutes.

Compared attacking production across player positions.

Examined the relationship between expected goals (xG) and actual goals.

Analyzed progressive carries, passes, and receptions.

Calculated Spearman correlations between scouting indicators and attacking output.

Compared actual goals and assists against expected goals and expected assists to explore finishing and creative output.

Key Findings

Cole Palmer, Michael Olise, and Erling Haaland ranked among the top players in goals and assists per 90 minutes.

Expected goals plus expected assists per 90 had the strongest correlation with actual goal contributions per 90 (0.875).

Expected goals per 90 (0.785) and expected assists per 90 (0.767) also showed strong relationships with attacking production.

Progressive receptions per 90 had a correlation of 0.734, while progressive carries per 90 had a correlation of 0.614.

Progressive passes per 90 showed a weaker relationship with attacking production (0.197).

Business Applications

Soccer clubs can use these findings to:

Identify productive attacking players.

Compare players using per-90-minute statistics.

Evaluate players who generate scoring opportunities.

Identify potential recruitment targets who may be outperforming or underperforming their expected statistics.

Combine statistical analysis with traditional scouting and match observation.

Limitations

This project analyzes one Premier League season, so the findings may not represent long-term player performance.

The 450-minute minimum helps reduce very small samples but does not eliminate sample-size differences. Player records are organized by club, meaning a player who represented multiple clubs can appear more than once.

Additionally, correlation does not establish causation. Expected goals and expected assists are closely related to actual attacking output, so their correlations should be interpreted carefully.

Project Structure

soccer_player_analysis.R — R analysis script

results/ — Exported CSV analysis tables and cleaned dataset

visualizations/ — Four saved data visualizations

README.md — Project overview and documentation

Data Sources

FBref: 2023–2024 Premier League Statistics

ISAR R Package

ISAR GitHub Repository

## Project Visualizations

### 1. Top 15 Attacking Players- Ranks the Premier League's top 15 attacking players based on goals and assists per 90 minutes, highlighting the most productive players.

![Top Attacking Players](visualizations/top_attacking_players%20%281%29.png)

### 2. Expected Goals vs. Actual Goals- Compares players' expected goals (xG) with their actual goals to identify players who scored above or below their expected output.

![Expected vs Actual Goals](visualizations/expected_vs_actual_goals%20%281%29.png)

### 3. Progressive Carries vs. Attacking Output- Examines the relationship between progressive carries and goal contributions per 90 minutes to explore how ball progression relates to attacking production.

![Progressive Carries](visualizations/progressive_carries_vs_output%20%281%29.png)

### 4. Scouting Indicators and Attacking Performance- Compares the correlation between key performance indicators and goal contributions, identifying which statistics have the strongest relationships with attacking output.

![Scouting Indicators](visualizations/scouting_indicators_correlation%20%281%29.png)
