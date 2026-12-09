WITH player_groups AS (
    SELECT
        YEARWEEK(register_time, 3) AS 注册周,
        CASE
            WHEN avg_online_minutes < 5  THEN '1. 不足5分钟'
            WHEN avg_online_minutes < 15 THEN '2. 5至不足15分钟'
            WHEN avg_online_minutes < 30 THEN '3. 15至不足30分钟'
            ELSE '4. 30分钟及以上'
        END AS 时长组,
        CASE
            WHEN prediction_pay_price > 0 THEN 1
            ELSE 0
        END AS 后续付费
    FROM brutal_age.players
    WHERE pay_price = 0
      AND prediction_pay_price IS NOT NULL
      AND avg_online_minutes >= 0
      AND register_time IS NOT NULL
)
SELECT
    注册周,
    时长组,
    COUNT(*) AS 组内玩家人数,
    SUM(后续付费) AS 后续首次付费人数,
    ROUND(100.0 * SUM(后续付费) / COUNT(*), 2) AS 首次付费率_百分比
FROM player_groups
GROUP BY 注册周, 时长组
ORDER BY 注册周, 时长组;
