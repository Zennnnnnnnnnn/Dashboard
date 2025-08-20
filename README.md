# Summoner's Dashboard: Early Game Analytics

## Overview
This project focuses on developing an **Early Game Analytics Dashboard** for League of Legends, using **SQL**, **Power BI**, and **ETL (Extract, Transform, Load)** processes to analyze large volumes of game data. The goal of this dashboard is to provide actionable insights into early-game strategies by visualizing key metrics such as win conditions, team performance, gold and experience differences, and objective control.

## Key Features
- **Data Processing & ETL**: 
  - Extracted, transformed, and loaded **10,000+ game data records** into a database.
  - Used **SQL** for processing and cleaning data to ensure quality for analysis.

- **Star Schema Design**:
  - Implemented a **Star Schema** in the database to optimize data for efficient querying and analysis.
  
- **Power BI Integration**:
  - Created interactive visualizations in **Power BI** to display key metrics like:
    - Win conditions
    - Team performance (KDA, gold difference, experience difference)
    - Objective control (e.g., dragon and herald kills)

- **Key Insights**:
  - **Blue Team**: Slightly better in vision control, jungle farming, and KDA.
  - **Red Team**: More successful at securing major objectives (dragons, heralds).
  - **Win Rate**: Despite Blue's advantages, **Red** performs better overall, with a higher win rate.

## Dashboard Screenshot
![Summoner's Dashboard Screenshot](dashboard.png)
