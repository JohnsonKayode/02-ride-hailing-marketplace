with bookings as (
    select *
    from {{ref ("stg_trips")}}
)

select * from bookings