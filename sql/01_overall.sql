SELECT
    COUNT(*) AS 首周未付费人数,
    SUM(CASE WHEN prediction_pay_price > 0 THEN 1 ELSE 0 END) AS 后续首次付费人数,
    ROUND(
        100.0 * SUM(CASE WHEN prediction_pay_price > 0 THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS 首次付费率_百分比
FROM brutal_age.players
WHERE pay_price = 0
  AND prediction_pay_price IS NOT NULL;