SELECT
            CASE
                WHEN MSISDN IS NOT NULL
                AND TRIM(TRY_CAST(MSISDN AS VARCHAR)) <> ''
                AND LOWER(TRIM(TRY_CAST(MSISDN AS VARCHAR))) <> 'null'
                THEN CASE
                        WHEN TRY_CAST(MSISDN AS VARCHAR) LIKE '20%'
                        THEN TRY_CAST(MSISDN AS VARCHAR)
                        ELSE '20' || TRY_CAST(MSISDN AS VARCHAR)
                    END
                ELSE '_N'
            END AS MSISDN,           
            TRY_CAST(
                timezone(
                    'Africa/Cairo',
                    to_timestamp(CAST(CREATION_DATE AS BIGINT) / 1000)
                ) AS DATE
            ) AS CREATION_DATE,
            TRY_CAST(SR_NUMBER AS VARCHAR) AS SR_NUMBER,
            TRY_CAST(CORRELATION_ID AS VARCHAR) AS CORRELATION_ID,
            TRY_CAST(SR_CUSTOMER_TYPE AS VARCHAR) AS SR_CUSTOMER_TYPE,
            CASE
            WHEN LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%assigned%'
                OR LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%closed%'
                OR LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%new%'
                OR LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%pending%'
                OR LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%ready%'
                OR LOWER(TRY_CAST(SR_STATUS AS VARCHAR)) LIKE '%resolved%'
                THEN 'Success'
                ELSE 'Fail'
            END AS SR_STATUS,
            TRY_CAST(SR_TYPE AS VARCHAR) AS SR_TYPE,
            TRY_CAST(SR_STATUS AS VARCHAR) AS SR_STATUS,
            TRY_CAST(SR_SLA AS VARCHAR) AS SR_SLA,
            FROM read_csv_auto(
                '{siebel_path}',
                ignore_errors=TRUE,
                all_varchar=TRUE,
                union_by_name=TRUE
            )
            WHERE TRY_CAST(MSISDN AS VARCHAR) NOT ILIKE '%MSISDN%'
            AND (
                (
                    TRY_CAST(SR_CATEGORY AS VARCHAR) ILIKE '%Robotics%'
                    AND TRY_CAST(SR_TYPE AS VARCHAR) ILIKE '%Suspension%'
                    AND TRY_CAST(SR_CASE AS VARCHAR) ILIKE '%Automatic Reactivation%'
                )
                OR
                (
                    TRY_CAST(SR_CATEGORY AS VARCHAR) ILIKE '%ADSL Process%'
                    AND TRY_CAST(SR_TYPE AS VARCHAR) ILIKE '%Follow up%'
                    AND TRY_CAST(SR_CASE AS VARCHAR) ILIKE '%Follow Up-IVR%'
                )
            )
