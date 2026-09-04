with source as (
    select * 
    from {{source('raw', 'raw_driver_incentives')}}
)

select * from source 