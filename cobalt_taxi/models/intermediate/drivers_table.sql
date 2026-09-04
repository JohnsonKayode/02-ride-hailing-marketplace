with drivers as (
    select *
    from {{ref('stg_drivers')}}
),

trips as (
    select *
    from {{ref('stg_trips')}}
),

trips_data_range as (
    select max(ended_at) as latest_date,
    min(started_at) as earliest_date
    from {{ref('stg_trips')}}
),

driver_date_range as (
    select max(onboarded_at) as latest_date,
    min(onboarded_at) as earliest_date
    from {{ref('stg_drivers')}}
),

activity_range as (
    select
        drivers.driver_id,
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
    from drivers
    left join trips
        on trips.driver_id = drivers.driver_id
),

activity_trips_count as (
    select driver_id,
    count(case when trip_active_last_3_months = true then driver_id end) as active_drivers_last_3_months,
    count(case when trip_active_last_6_months = true then driver_id end) as active_drivers_last_6_months,
    count(case when trip_active_last_9_months = true then driver_id end) as active_drivers_last_9_months,
    count(case when trip_active_last_12_months = true then driver_id end) as active_drivers_last_12_months
    from activity_range
    group by driver_id
),

driver_activity as (
    select
        drivers.driver_id,
        case
            when activity_trips_count.active_drivers_last_3_months >= 3 then true
            else false
        end as active_3_months,
        case
            when activity_trips_count.active_drivers_last_6_months >= 3 then true
            else false
        end as active_6_months,
        case
            when activity_trips_count.active_drivers_last_9_months >= 3 then true
            else false
        end as active_9_months,
        case
            when activity_trips_count.active_drivers_last_12_months >= 3 then true
            else false
        end as active_12_months
    from drivers
    left join activity_trips_count
        on activity_trips_count.driver_id = drivers.driver_id
)



select count(distinct driver_id) as total_drivers,
    count(distinct case when active_3_months = true then driver_id end) as active_drivers_last_3_months,
    count(distinct case when active_6_months = true then driver_id end) as active_drivers_last_6_months,
    count(distinct case when active_9_months = true then driver_id end) as active_drivers_last_9_months,
    count(distinct case when active_12_months = true then driver_id end) as active_drivers_last_12_months,
    from driver_activity

{# Check when the driver llast got a ride, running drivers table onboarded at with trips driver_id, requested_at ad accepted_at  #}