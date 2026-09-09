with source as (
    select * 
    from {{source('raw', 'raw_riders')}}
) 

select * from source 