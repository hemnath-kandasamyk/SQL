-- 3808. Find Emotionally Consistent Users
SELECT
    user_id,
    reaction dominant_reaction,
    ROUND(cnt/total ,2)  reaction_ratio
FROM
    (
        SELECT
            user_id,
            reaction,
            COUNT(*) OVER(PARTITION BY user_id,reaction) cnt,
            count(*) over(PARTITION BY user_id) total
        FROM
            REACTIONS
        ORDER BY
            cnt DESC
    )t
WHERE
    total >=5 AND 
    (cnt/total) >=0.6
GROUP BY
    user_id
ORDER BY
    reaction_ratio DESC,
    user_id;
