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
        julianday('now') - julianday(substr(dtCreated, 1, 10)) AS accountAge

    FROM clients
),

tb_tx_summary AS (

    SELECT
        idClient,
        COUNT(idTransaction)                                    AS qtyTransactionsLifetime,
        COUNT(CASE WHEN diffDate <= 56 THEN idTransaction END)  AS qtyTransactionsD56,
        COUNT(CASE WHEN diffDate <= 28 THEN idTransaction END)  AS qtyTransactionsD28,
        COUNT(CASE WHEN diffDate <= 14 THEN idTransaction END)  AS qtyTransactionsD14,
        COUNT(CASE WHEN diffDate <= 7  THEN idTransaction END)  AS qtyTransactionsD7,
        min(diffDate)          
                                                             AS lastTransaction,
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
)

SELECT
    t1.*,
    t2.accountAge

FROM tb_tx_summary AS t1

LEFT JOIN tb_clients AS t2
    ON t1.idClient = t2.idClient;
