WITH returns AS
(
    SELECT
        sales_id,
        date_sk,
        store_sk,
        product_sk,
        returned_qty,
        return_reason,
        refund_amount
    FROM 
        {{ ref('bronze_returns') }}
)
, products AS
(
    SELECT 
        product_sk,
        category
    FROM
        {{ ref('bronze_product') }}
)
, joined_query AS
(
SELECT
        sales_id,
        returned_qty,
        return_reason,
        refund_amount,
        category
    FROM
        returns
    JOIN
        products ON returns.product_sk = products.product_sk
)
SELECT
    return_reason,
    category,
    sum(refund_amount) as total_refund_amount
FROM
    joined_query
GROUP BY 
    return_reason,
    category
ORDER BY
    total_refund_amount DESC