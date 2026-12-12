{# People who book rides #}
{# Gettig riders that requested, ad completed trips that are not flagged as fraud #}
with
    trips as (select * from {{ ref("stg_trips") }}),

    dates_trips as (
        select max(requested_at) as max_date, min(requested_at) as min_date
        from {{ ref("stg_trips") }}
    ),
    riders as (
        select * 
        from {{ ref("stg_riders") }}
    ),

    {# Solving for rider account status in duration of 3 months interval #}
    rider_active_status as (
        select 
            rider_id,
            account_status,
            case
                when account_status = 'active' then true
                else false
            end as rider_active,
            case
                when account_status = 'guest' then true
                else false
            end as rider_guest,
            case
                when account_status = 'dormant' then true
                else false
            end as rider_dormant,
            case
                when account_status = 'suspended' then true
                else false
            end as rider_suspended,
        from riders
    ),

    rider_active_status_count as (
        select
            count(case when rider_active = true then rider_id end) as active_riders,
            count(case when rider_guest = true then rider_id end) as guest_riders,
            count(case when rider_dormant = true then rider_id end) as dormant_riders,
            count(case when rider_suspended = true then rider_id end) as suspended_riders
        from rider_active_status
    ),

    rider_trip_request as(
        select 
            distinct rider_id,
            max (case
                when trips.requested_at >= dateadd('month', -3, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_request_last_3_months,
            max (case
                when trips.requested_at >= dateadd('month', -6, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_request_last_6_months,
            max (case
                when trips.requested_at >= dateadd('month', -9, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_request_last_9_months,
            max (case
                when trips.requested_at >= dateadd('month', -12, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_request_last_12_months,
        from trips
        group by rider_id
    ),

    rider_trip_request_count as (
        select
            count(case when trip_request_last_3_months = 1 then rider_id end) as riders_trip_requested_last_3_months,
            count(case when trip_request_last_6_months = 1 then rider_id end) as riders_trip_requested_last_6_months,
            count(case when trip_request_last_9_months = 1 then rider_id end) as riders_trip_requested_last_9_months,
            count(case when trip_request_last_12_months = 1 then rider_id end) as riders_trip_requested_last_12_months
        from rider_trip_request
    ),

    completed_trips as (
        select rider_id,
            max (case
                when trips.trip_status = 'completed' and trips.requested_at >= dateadd('month', -3, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_last_3_months,
            max (case
                when trips.trip_status = 'completed' and trips.requested_at >= dateadd('month', -6, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_last_6_months,
            max (case
                when trips.trip_status = 'completed' and trips.requested_at >= dateadd('month', -9, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_last_9_months,
            max (case
                when trips.trip_status = 'completed' and trips.requested_at >= dateadd('month', -12, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_last_12_months,
        from trips
        group by rider_id
    ),

    completed_trips_count as (
        select
            count(case when trip_completed_last_3_months = 1 then rider_id end) as riders_completed_trips_last_3_months,
            count(case when trip_completed_last_6_months = 1 then rider_id end) as riders_completed_trips_last_6_months,
            count(case when trip_completed_last_9_months = 1 then rider_id end) as riders_completed_trips_last_9_months,
            count(case when trip_completed_last_12_months = 1 then rider_id end) as riders_completed_trips_last_12_months
        from completed_trips
    ),


    completed_non_fraud_trips as (
        select rider_id,
            max (case
                when trips.trip_status = 'completed' and trips.is_fraud_flagged = false and trips.requested_at >= dateadd('month', -3, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_non_fraud_last_3_months,
            max (case
                when trips.trip_status = 'completed' and trips.is_fraud_flagged = false and trips.requested_at >= dateadd('month', -6, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_non_fraud_last_6_months,
            max (case
                when trips.trip_status = 'completed' and trips.is_fraud_flagged = false and trips.requested_at >= dateadd('month', -9, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_non_fraud_last_9_months,
            max (case
                when trips.trip_status = 'completed' and trips.is_fraud_flagged = false and trips.requested_at >= dateadd('month', -12, (select max(requested_at) from trips)) 
                then 1
                else 0
            end
            ) = 1 as trip_completed_non_fraud_last_12_months,
        from trips
        group by rider_id
    ),

    completed_non_fraud_trips_count as (
        select
            count(case when trip_completed_non_fraud_last_3_months = 1 then rider_id end) as riders_completed_non_fraud_trips_last_3_months,
            count(case when trip_completed_non_fraud_last_6_months = 1 then rider_id end) as riders_completed_non_fraud_trips_last_6_months,
            count(case when trip_completed_non_fraud_last_9_months = 1 then rider_id end) as riders_completed_non_fraud_trips_last_9_months,
            count(case when trip_completed_non_fraud_last_12_months = 1 then rider_id end) as riders_completed_non_fraud_trips_last_12_months
        from completed_non_fraud_trips
    )

select * from rider_trip_request_count

    {# activity_range as (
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
        on trips.rider_id = riders.rider_id
    ),

    activity_trips_count as (
    select rider_id,
    count(case when trip_active_last_3_months = true then rider_id end) as active_riders_last_3_months,
    count(case when trip_active_last_6_months = true then rider_id end) as active_riders_last_6_months,
    count(case when trip_active_last_9_months = true then rider_id end) as active_riders_last_9_months,
    count(case when trip_active_last_12_months = true then rider_id end) as active_riders_last_12_months
    from activity_range
    group by rider_id
    )
 #}   


