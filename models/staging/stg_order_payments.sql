select
    order_id,
    payment_sequential as payment_sequence,
    payment_type,
    payment_installments as installments,
    cast(payment_value as decimal(12, 2)) as payment_value
from {{ source('olist', 'order_payments') }}
