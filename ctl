SELECT
            TRY_CAST('{run_date_formatted}' AS DATE) AS RUN_DATE,
           SUBSTR(TRY_CAST(Audit_Timestamp AS VARCHAR), 1, 10) AS TRANSACTION_TIMESTAMP,
            regexp_extract(
                filename,
                '[^/]+$'
            ) AS INPUT_FILENAME,
            '2' || TRY_CAST(Audit_CallerNumber AS VARCHAR) AS MSISDN,
            CASE WHEN TRY_CAST(Audit_TransactionStatus AS VARCHAR) ILIKE '%SUCCESS%'
                 THEN 'Success' ELSE 'Fail' END AS TRANSACTION_STATUS,
            TRY_CAST(Audit_TransactionType AS VARCHAR) AS TRANSACTION_TYPE,
            TRY_CAST(Audit_CorrelationID AS VARCHAR) AS CORRELATION_ID,
            'VOICE_BOT' AS MONITORING_POINT
