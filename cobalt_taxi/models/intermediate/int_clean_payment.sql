with payment as (
    select *
    from {{ref('stg_payments')}}
),

{# clean_payment as (
    select *,
    from payment
    where payment_status = 'captured'
) #}

clean_payment as (
    select *
    from payment
    where payment_status = 'captured'
    qualify row_number() over (
        partition by trip_id
        order by captured_at, payment_id
    ) = 1
)


select count(*)
from clean_payment