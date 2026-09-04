with identity_check as (
    select
        driver_id,
        count(*) as row_count
    from {{ref('stg_drivers')}}
    group by driver_id
    having count(*) > 1
)

select count(driver_id) from identity_check;