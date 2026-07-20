# user-activity-email-analytics-sql
BigQuery SQL pipeline for analyzing user registration dynamics and email marketing engagement (sends, opens, visits) to identify top 10 performing geographic markets.

## Overview & Business Goal
This project provides an analytical BigQuery SQL pipeline that merges user registration dynamics with email marketing engagement metrics (sends, opens, link clicks).

The goal is to analyze user activity across geographic regions, evaluate retention attributes (send_interval, is_verified, is_unsubscribed), and identify Top 10 performing countries.

## Tech Approach & Key Metrics
* Dual Grain Aggregation (UNION DISTINCT): Keeps registration dates and email dispatch dates independent to avoid cardinality fan-out.
* Window Functions & Ranking: Uses SUM() OVER(PARTITION BY ...) for global country totals and DENSE_RANK() to isolate Top 10 markets.
* CTE Modular Structure: Standardized SQL transformation pipeline across 4 clean CTE stages.

## Output Metrics:
* Core Volume: *account_cnt, sent_msg, open_msg, visit_msg*
* Country Aggregates & Ranks: *total_country_account_cnt, total_country_sent_cnt, rank_total_country_account_cnt, rank_total_country_sent_cnt*

## Data Schema
The analysis querying data from data-analytics-mate.DA schema joining 7 relational tables:
session_params ➔ session ➔ account_session ➔ account ➔ email_sent (with LEFT JOIN on email_open & email_visit).

## SQL Implementation
The complete SQL code for the project can be viewed in the file: [`sql/user_email_activity.sql`](./sql/user_email_activity.sql)

## Business Use Cases & Value
* Geographic Market Prioritization: Quickly isolate top revenue/acquisition driver countries (Top 10) to focus retention and regional email campaign budgets.
* Email Engagement Funneling: Analyze the conversion rate from sent_msg $\rightarrow$ open_msg $\rightarrow$ visit_msg segmented by account verification and subscriber preferences.
* Churn & Unsubscribe Monitoring: Track unsubscribe rates (is_unsubscribed) across different configured send_interval choices to optimize dispatch frequency.
