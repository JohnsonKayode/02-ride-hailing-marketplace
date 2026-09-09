with riders as (
    select *
    from {{ref('stg_riders')}}
),

deduplicated_riders as (
    select rider_id, account_status
    from riders
    qualify row_number() over (
        partition by rider_id
        order by account_status desc
    ) = 1
),

trips as (
    select *
    from {{ref('stg_trips')}}
),


activity_range as (
    select
        riders.rider_id,
        trips.trip_id,
        trips.accepted_at,
        case
            when trips.requested_at >= dateadd('month', -3, (select max(accepted_at) from trips))
            then true
            else false
        end as trip_active_last_3_months,
        case
            when trips.requested_at >= dateadd('month', -6, (select max(accepted_at) from trips))
            then true
            else false
        end as trip_active_last_6_months,
        case
            when trips.requested_at >= dateadd('month', -9, (select max(accepted_at) from trips))
            then true
            else false
        end as trip_active_last_9_months,
        case
            when trips.requested_at >= dateadd('month', -12, (select max(accepted_at) from trips))
            then true
            else false
        end as trip_active_last_12_months
    from riders
    left join trips
        on riders.rider_id = trips.rider_id
),

active_riders as (
    select
        rider_id,
        max(case when trip_active_last_3_months then 1 else 0 end) as is_active_3mo,
        max(case when trip_active_last_6_months then 1 else 0 end) as is_active_6mo,
        max(case when trip_active_last_9_months then 1 else 0 end) as is_active_9mo,
        max(case when trip_active_last_12_months then 1 else 0 end) as is_active_12mo
    from activity_range
    group by rider_id
)

select
    sum(is_active_3mo) as total_active_riders_3mo,
    sum(is_active_6mo) as total_active_riders_6mo,
    sum(is_active_9mo) as total_active_riders_9mo,
    sum(is_active_12mo) as total_active_riders_12mo
from active_riders