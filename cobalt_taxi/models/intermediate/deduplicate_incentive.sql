with total_payment as (
    select *
    from {{ref('stg_incentives')}}
),


test as (
    SELECT driver_id, COUNT(*) AS row_count,
    sum(bonus_amount) as total_bonus
    FROM {{ref('stg_incentives')}}
    GROUP BY driver_id
    HAVING COUNT(*) > 1
)





select * from duplicate_removed