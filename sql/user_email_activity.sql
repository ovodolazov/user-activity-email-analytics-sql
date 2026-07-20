WITH union_data AS (
SELECT
  s.date,
  sp.country,
  ac.send_interval,
  ac.is_verified,
  ac.is_unsubscribed,
  COUNT(acs.account_id) AS account_cnt,
  0 AS sent_msg,
  0 AS open_msg,
  0 AS visit_msg
FROM `data-analytics-mate.DA.session_params` sp
JOIN `data-analytics-mate.DA.session` s
ON sp.ga_session_id = s.ga_session_id
JOIN `data-analytics-mate.DA.account_session` acs
ON acs.ga_session_id = sp.ga_session_id
JOIN `data-analytics-mate.DA.account` ac
ON acs.account_id = ac.id
GROUP BY
  s.date,
  sp.country,
  ac.send_interval,
  ac.is_verified,
  ac.is_unsubscribed
UNION DISTINCT
SELECT
  DATE_ADD(s.date, INTERVAL es.sent_date day) AS sent_date,
  sp.country,
  ac.send_interval,
  ac.is_verified,
  ac.is_unsubscribed,
  0 AS account_cnt,
  COUNT(DISTINCT es.id_message) AS sent_msg,
  COUNT(DISTINCT eo.id_message) AS open_msg,
  COUNT(DISTINCT ev.id_message) AS visit_msg
FROM `data-analytics-mate.DA.session_params` sp
JOIN `data-analytics-mate.DA.session` s
ON sp.ga_session_id = s.ga_session_id
JOIN `data-analytics-mate.DA.account_session` acs
ON acs.ga_session_id = sp.ga_session_id
JOIN `data-analytics-mate.DA.account` ac
ON acs.account_id = ac.id
JOIN `data-analytics-mate.DA.email_sent` es
ON ac.id = es.id_account
LEFT JOIN `data-analytics-mate.DA.email_open` eo
ON es.id_message = eo.id_message
LEFT JOIN `data-analytics-mate.DA.email_visit` ev
ON es.id_message = ev.id_message
GROUP BY
  sent_date,
  sp.country,
  ac.send_interval,
  ac.is_verified,
  ac.is_unsubscribed
),




-- aggregate data to remove unnecessary zeros
union_data2 AS (
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  SUM(account_cnt) AS account_cnt,
  SUM(sent_msg) AS sent_msg,
  SUM(open_msg) AS open_msg,
  SUM(visit_msg) AS visit_msg
FROM union_data
GROUP BY
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed
),




-- add window functions to count total accounts and messages within countries
aggregated_data AS (
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  SUM(account_cnt) OVER(PARTITION BY country) AS total_country_account_cnt,
  SUM(sent_msg) OVER(PARTITION BY country) AS total_country_sent_cnt
FROM union_data2
),




--rank countries by the number of accounts and messages
final AS (
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  DENSE_RANK() OVER(ORDER BY total_country_account_cnt DESC) AS rank_total_country_account_cnt,
  DENSE_RANK() OVER(ORDER BY total_country_sent_cnt DESC) AS rank_total_country_sent_cnt
FROM aggregated_data
)




-- final query only with top 10 countries by number of total accounts
SELECT
date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  rank_total_country_account_cnt,
  rank_total_country_sent_cnt
FROM final
WHERE rank_total_country_account_cnt <= 10 OR rank_total_country_sent_cnt <= 10
