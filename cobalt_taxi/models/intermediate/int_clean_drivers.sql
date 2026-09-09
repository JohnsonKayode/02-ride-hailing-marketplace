with
    int_drivers_resolved as (
        select *
        from {{ ref("stg_drivers") }}
        qualify
            row_number() over (partition by driver_id order by onboarded_at desc) = 1
    ),

    trips as (select * from {{ ref("stg_trips") }}),
    identity_check as (
        select driver_id, count(*) as row_count
        from int_drivers_resolved
        group by driver_id
        having count(driver_id) > 1
    ),

    {# joint_driver as (
    select
    drivers.driver_id,
    trips.trip_id,
    trips.accepted_at
    from int_drivers_resolved as drivers
    left join trips
    on trips.driver_id = drivers.driver_id
), #}
    driver_and_trips as (
        select
            drivers.driver_id, drivers.onboarded_at,
            count(trips.trip_id) as trip_count
        from {{ ref("stg_drivers") }} as drivers
        left join {{ ref("stg_trips") }} as trips
        on trips.driver_id = drivers.driver_id
        group by drivers.driver_id, drivers.onboarded_at
    ),

    driver_with_trips as (
        select *
        from {{ ref("stg_drivers") }} as drivers
        left join
            driver_and_trips
            on drivers.driver_id = driver_and_trips.driver_id
            and drivers.onboarded_at = driver_and_trips.onboarded_at
        qualify
            row_number() over (
                partition by drivers.driver_id
                order by driver_and_trips.trip_count desc
            )
            = 1
    )

select *
from driver_with_trips
;
