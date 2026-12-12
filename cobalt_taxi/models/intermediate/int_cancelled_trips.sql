{# How should cancelled trips be classified?** Are billed cancellations (rider charged a fee, or driver already arrived) revenue, a fee line, or leakage? Do zero-fare and `no_driver_found` cancellations belong in GMV at all? #}

with trips as (
    select *
    from {{ref("stg_trips")}}
),

    riders as (
        select * 
        from {{ ref("stg_riders") }}
    ),

    reason as (
        select distinct cancel_reason
        from trips
    ),

    cancelled_trips as ( 
        select
            CASE
                WHEN trip_status = 'completed'                          THEN 'completed'
                WHEN trip_status = 'cancelled' AND gross_fare > 0 and cancel_reason = 'rider_cancel' THEN 'billed_rider_cancellation'
                WHEN trip_status = 'cancelled' AND gross_fare > 0 and cancel_reason = 'driver_cancel' THEN 'billed_driver_cancellation'
                WHEN trip_status = 'cancelled' AND gross_fare > 0 and cancel_reason = 'no_driver_found' THEN 'billed_no_driver_found_cancellation'
                WHEN trip_status = 'cancelled' AND gross_fare > 0 and cancel_reason = 'rider_no_show' THEN 'billed_rider_no_show_cancellation'
                WHEN trip_status = 'cancelled' AND cancel_reason = 'rider_cancel' THEN 'unbilled_rider_cancellation'
                WHEN trip_status = 'cancelled' AND cancel_reason = 'driver_cancel' THEN 'unbilled_driver_cancellation'
                WHEN trip_status = 'cancelled' AND cancel_reason = 'no_driver_found' THEN 'unbilled_no_driver_found_cancellation'
                WHEN trip_status = 'cancelled' AND cancel_reason = 'rider_no_show' THEN 'unbilled_rider_no_show_cancellation'
                ELSE                                                         'Not_billed_cancellation'
            END AS trip_category,
        COUNT(*) AS trip,
        SUM(gross_fare) AS gross_fare
        FROM trips
        WHERE is_fraud_flagged = false
        GROUP BY trip_category
    )

    {# cancelled_trips as (
    select
        case
            when trip_status = 'completed' then 'completed'
            when trip_status = 'cancelled'
                 and cancel_reason in ('rider_cancel', 'driver_cancel', 'no_driver_found', 'rider_no_show')
            then iff(gross_fare > 0, 'billed_', 'unbilled_')
                 || replace(cancel_reason, '_cancel', '')
                 || '_cancellation'
            else 'Not_billed_cancellation'
        end as trip_category,
        count(*)        as trips,
        sum(gross_fare) as gross_fare
    from trips
    where is_fraud_flagged = false
    group by 1
    ) #}

select * from cancelled_trips