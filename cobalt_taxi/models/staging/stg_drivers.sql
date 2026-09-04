with source as (
    select * 
    from {{source('raw', 'raw_drivers')}}
)

select * from source 