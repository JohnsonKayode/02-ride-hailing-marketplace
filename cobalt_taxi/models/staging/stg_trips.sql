with source as (
    select * 
    from {{source('raw', 'raw_trips')}}
)

select * from source 