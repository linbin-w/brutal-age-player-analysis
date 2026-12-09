WITH player_groups AS (
    -- 第一步：筛选首周未付费玩家，标记注册周、时长组和后续付费状态
    SELECT
        YEARWEEK(register_time, 3) AS 注册周,
        CASE
            WHEN avg_online_minutes < 5  THEN '不足5分钟'
            WHEN avg_online_minutes < 15 THEN '5至不足15分钟'
            WHEN avg_online_minutes < 30 THEN '15至不足30分钟'
            ELSE '30分钟及以上'
        END AS 时长组,
        CASE
            WHEN prediction_pay_price > 0 THEN 1
            ELSE 0
        END AS 后续付费
    FROM brutal_age.players
    WHERE pay_price = 0
      AND avg_online_minutes >= 0
      AND prediction_pay_price IS NOT NULL
      AND register_time IS NOT NULL
),
 weekly_rates AS (
    -- 第二步：计算每个注册周、每个时长组的首次付费率
    SELECT
        注册周,
        时长组,
        100.0 * SUM(后续付费) / COUNT(*) AS 首次付费率
    FROM player_groups
    GROUP BY 注册周, 时长组
),
weekly_ranks AS (
    -- 第三步：在同一注册周内给各组排名，并数出这一周有几个组
    SELECT
        注册周,
        时长组,
        DENSE_RANK() OVER (
            PARTITION BY 注册周
            ORDER BY 首次付费率 DESC
        ) AS 周内排名,
        COUNT(*) OVER (PARTITION BY 注册周) AS 本周组数
    FROM weekly_rates
)
-- 第四步：取出每个可比较周的“30分钟及以上”组，统计它排第一的周数
SELECT
    COUNT(*) AS 可比较周数,
    COUNT(CASE WHEN 周内排名 = 1 THEN 1 END) AS 30分钟及以上组有几周排第一
FROM weekly_ranks
WHERE 时长组 = '30分钟及以上'
  AND 本周组数 = 4;