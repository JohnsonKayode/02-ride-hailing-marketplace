with source as (
    select * 
    from {{source('raw', 'raw_payments')}}
)

select * from source 