with customers as (

    select * from {{ source('fita', 'customers_master') }}

)

select * from customers
