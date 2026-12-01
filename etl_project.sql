WITH tb_transactions AS (

    SELECT
        idTransaction,
        idClient,
        datetime(substr(dtCreated, 1, 19)) AS dtCreated,
        qtyPoints,
        julianday('now') - julianday(substr(dtCreated, 1, 10)) AS diffDate

    FROM transactions
),

tb_clients AS (

    SELECT
        idClient,
        datetime(substr(dtCreated, 1, 19)) AS dtCreated,
        CAST(julianday('now') - julianday(substr(dtCreated, 1, 10)) AS INTEGER) AS accountAge

    FROM clients
),

tb_tx_summary AS (

    SELECT
        idClient,
        COUNT(idTransaction)                                                        AS qtyTransactionsLifetime,
        COUNT(CASE WHEN diffDate <= 56 THEN idTransaction END)                      AS qtyTransactionsD56,
        COUNT(CASE WHEN diffDate <= 28 THEN idTransaction END)                      AS qtyTransactionsD28,
        COUNT(CASE WHEN diffDate <= 14 THEN idTransaction END)                      AS qtyTransactionsD14,
        COUNT(CASE WHEN diffDate <= 7  THEN idTransaction END)                      AS qtyTransactionsD7,
        min(diffDate)                                                               AS lastTransaction,
        sum(qtyPoints)                                                              AS ptsBalance,
        sum(CASE WHEN qtyPoints > 0 THEN qtyPoints ELSE 0 END)                      AS ptsEarnedLifetime,
        sum(CASE WHEN qtyPoints > 0 AND diffDate <= 56 THEN qtyPoints ELSE 0 END)   AS ptsEarnedD56,
        sum(CASE WHEN qtyPoints > 0 AND diffDate <= 28 THEN qtyPoints ELSE 0 END)   AS ptsEarnedD28,
        sum(CASE WHEN qtyPoints > 0 AND diffDate <= 14 THEN qtyPoints ELSE 0 END)   AS ptsEarnedD14,
        sum(CASE WHEN qtyPoints > 0 AND diffDate <= 7  THEN qtyPoints ELSE 0 END)   AS ptsEarnedD7,

        sum(CASE WHEN qtyPoints < 0 THEN qtyPoints ELSE 0 END)                      AS ptsSpentLifetime,
        sum(CASE WHEN qtyPoints < 0 AND diffDate <= 56 THEN qtyPoints ELSE 0 END)   AS ptsSpentD56,
        sum(CASE WHEN qtyPoints < 0 AND diffDate <= 28 THEN qtyPoints ELSE 0 END)   AS ptsSpentD28,
        sum(CASE WHEN qtyPoints < 0 AND diffDate <= 14 THEN qtyPoints ELSE 0 END)   AS ptsSpentD14,
        sum(CASE WHEN qtyPoints < 0 AND diffDate <= 7  THEN qtyPoints ELSE 0 END)   AS ptsSpentD7

    FROM tb_transactions

    GROUP BY idClient
),


tb_tx_product AS (

    SELECT
        t1.*,
        t3.descProductName,
        t3.descProductCategory

    FROM tb_transactions AS t1

    LEFT JOIN transaction_product AS t2
        ON t1.idTransaction = t2.idTransaction

    LEFT JOIN products AS t3
        ON t2.idProduct = t3.idProduct
),

tb_client_product AS (

    SELECT
        idClient,
        descProductName,
        count(*)                                                AS qtyLifetime,
        count(CASE WHEN diffDate <= 56 THEN idTransaction END)  AS qtyD56,
        count(CASE WHEN diffDate <= 28 THEN idTransaction END)  AS qtyD28,
        count(CASE WHEN diffDate <= 14 THEN idTransaction END)  AS qtyD14,
        count(CASE WHEN diffDate <= 7  THEN idTransaction END)  AS qtyD7

    FROM tb_tx_product

    GROUP BY idClient, descProductName
)

tb_client_product_rn AS (SELECT
    *,
    row_number() OVER (PARTITION BY idClient ORDER BY qtyLifetime DESC) AS rnLifetime,
    row_number() OVER (PARTITION BY idClient ORDER BY qtyD56 DESC)      AS rnD56,
    row_number() OVER (PARTITION BY idClient ORDER BY qtyD28 DESC)      AS rnD28,
    row_number() OVER (PARTITION BY idClient ORDER BY qtyD14 DESC)      AS rnD14,
    row_number() OVER (PARTITION BY idClient ORDER BY qtyD7 DESC)       AS rnD7

FROM tb_client_product;
),

tb_join AS (

    SELECT
        t1.*,
        t2.accountAge,
        t3.descProductName AS productLifetime

    FROM tb_tx_summary AS t1

    LEFT JOIN tb_clients AS t2
        ON t1.idClient = t2.idClient

    LEFT JOIN tb_client_product_rn as t3
    ON t1.idClient = t3.idClient
    AND t3.rnLifetime = 1
)

SELECT * FROM tb_join
ORDER BY idClient
