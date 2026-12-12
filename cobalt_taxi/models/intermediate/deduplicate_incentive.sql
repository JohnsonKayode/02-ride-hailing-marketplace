{# 3. **What is a "fraudulent" trip, and how does it flow through revenue?** The flag arrives *after* the trip. Does fraud GMV get reversed out? Is the driver's incentive on a fraud trip clawed back, and if so, in which period? #}


with incentive as (
    select *
    from {{ref('stg_incentives')}}
),


test as (
    SELECT driver_id, COUNT(*) AS row_count,
    sum(bonus_amount) as total_bonus
    FROM {{ref('stg_incentives')}}
    GROUP BY driver_id
    HAVING COUNT(*) > 1
),

campaign as (
    select distinct campaign
    from incentive
)





select * from test