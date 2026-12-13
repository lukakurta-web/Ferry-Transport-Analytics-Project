/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure loads the data from the Bronze tables into the four
    Silver tables: sales, travel, boarding, and fuel.

Parameters:
    None.

Usage Example:
    EXEC silver.load_silver;
===============================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        TRUNCATE TABLE silver.sales;

        WITH deduplicated_sales AS (
            SELECT DISTINCT *
            FROM bronze.sales
        ),
          
        cleaned_sales AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                NULLIF(TRIM(REPLACE(
                    UPPER(payment_method)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )), '') AS payment_method,
                travel_date,
                departure_time,
                TRIM(REPLACE(
                    UPPER(ferry_route)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ferry_route,
                UPPER(TRIM(departure_port)) AS departure_port,
                UPPER(TRIM(destination_port)) AS destination_port,
                booking_reference,
                order_id,
                UPPER(NULLIF(TRIM(line_code), '')) AS line_code,
                TRIM(REPLACE(
                    UPPER(ship_name)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ship_name,
                UPPER(TRIM(ticket_category)) AS ticket_category,
                invoice_note,
                ticket_note,
                NULLIF(TRIM(sales_partner), '') AS sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                UPPER(TRIM(transaction_type)) AS transaction_type,
                reporting_period
            FROM deduplicated_sales
        ),

        standardized_sales AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                payment_method,
                travel_date,
                departure_time,
                REPLACE(
                    REPLACE(
                        REPLACE(
                            ferry_route,
                            'BRIAR HAVEN', 'BRIARHAVEN'
                        ),
                        'DUNMERE-QUAY', 'DUNMERE QUAY'
                    ),
                    'EMBER-WICK', 'EMBERWICK'
                ) AS ferry_route,
                CASE
                    WHEN departure_port = 'BRIAR HAVEN'
                        THEN 'BRIARHAVEN'
                    WHEN departure_port = 'DUNMERE-QUAY'
                        THEN 'DUNMERE QUAY'
                    WHEN departure_port = 'EMBER-WICK'
                        THEN 'EMBERWICK'
                    ELSE departure_port
                END AS departure_port,
                CASE
                    WHEN destination_port = 'BRIAR HAVEN'
                        THEN 'BRIARHAVEN'
                    WHEN destination_port = 'DUNMERE-QUAY'
                        THEN 'DUNMERE QUAY'
                    WHEN destination_port = 'EMBER-WICK'
                        THEN 'EMBERWICK'
                    ELSE destination_port
                END AS destination_port,
                booking_reference,
                order_id,
                line_code,
                CASE
                    WHEN ship_name = 'AMBER-PETREL'
                        THEN 'AMBER PETREL'
                    WHEN ship_name = 'MOONLIT-PUFFIN'
                        THEN 'MOONLIT PUFFIN'
                    ELSE ship_name
                END AS ship_name,
                ticket_category,
                invoice_note,
                ticket_note,
                sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                transaction_type,
                reporting_period
            FROM cleaned_sales
        ),

        formatted_sales AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                payment_method,
                travel_date,
                departure_time,
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(ferry_route, ' - ', '-'),
                            ' -', '-'
                        ),
                        '- ', '-'
                    ),
                    '-', ' - '
                ) AS ferry_route,
                departure_port,
                destination_port,
                booking_reference,
                order_id,
                line_code,
                ship_name,
                ticket_category,
                invoice_note,
                ticket_note,
                sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                transaction_type,
                reporting_period
            FROM standardized_sales
        )

        INSERT INTO silver.sales (
            sale_date,
            invoice_id,
            customer,
            invoice_timestamp,
            ticket_id,
            payment_method,
            travel_date,
            departure_time,
            ferry_route,
            departure_port,
            destination_port,
            booking_reference,
            order_id,
            line_code,
            ship_name,
            ticket_category,
            invoice_note,
            ticket_note,
            sales_partner,
            quantity,
            ticket_price,
            revenue,
            vat,
            port_fee,
            transaction_id,
            transaction_type,
            reporting_period
        )
        SELECT
            sale_date,
            invoice_id,
            customer,
            invoice_timestamp,
            ticket_id,
            payment_method,
            travel_date,
            departure_time,
            ferry_route,
            departure_port,
            destination_port,
            booking_reference,
            order_id,
            line_code,
            ship_name,
            ticket_category,
            invoice_note,
            ticket_note,
            sales_partner,
            quantity,
            ticket_price,
            revenue,
            vat,
            port_fee,
            transaction_id,
            transaction_type,
            reporting_period
        FROM formatted_sales;

        TRUNCATE TABLE silver.travel;

        WITH deduplicated_travel AS (
            SELECT DISTINCT *
            FROM bronze.travel
        ),

        cleaned_travel AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                NULLIF(TRIM(REPLACE(
                    UPPER(payment_method)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )), '') AS payment_method,
                travel_date,
                departure_time,
                TRIM(REPLACE(
                    UPPER(ferry_route)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ferry_route,
                UPPER(TRIM(departure_port)) AS departure_port,
                UPPER(TRIM(destination_port)) AS destination_port,
                booking_reference,
                order_id,
                UPPER(NULLIF(TRIM(line_code), '')) AS line_code,
                TRIM(REPLACE(
                    UPPER(ship_name)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ship_name,
                UPPER(TRIM(ticket_category)) AS ticket_category,
                invoice_note,
                ticket_note,
                NULLIF(TRIM(sales_partner), '') AS sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                UPPER(TRIM(transaction_type)) AS transaction_type,
                reporting_period
            FROM deduplicated_travel
        ),

        standardized_travel AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                payment_method,
                travel_date,
                departure_time,
                REPLACE(
                    REPLACE(
                        REPLACE(
                            ferry_route,
                            'BRIAR HAVEN', 'BRIARHAVEN'
                        ),
                        'DUNMERE-QUAY', 'DUNMERE QUAY'
                    ),
                    'EMBER-WICK', 'EMBERWICK'
                ) AS ferry_route,
                CASE
                    WHEN departure_port = 'BRIAR HAVEN'
                        THEN 'BRIARHAVEN'
                    WHEN departure_port = 'DUNMERE-QUAY'
                        THEN 'DUNMERE QUAY'
                    WHEN departure_port = 'EMBER-WICK'
                        THEN 'EMBERWICK'
                    ELSE departure_port
                END AS departure_port,
                CASE
                    WHEN destination_port = 'BRIAR HAVEN'
                        THEN 'BRIARHAVEN'
                    WHEN destination_port = 'DUNMERE-QUAY'
                        THEN 'DUNMERE QUAY'
                    WHEN destination_port = 'EMBER-WICK'
                        THEN 'EMBERWICK'
                    ELSE destination_port
                END AS destination_port,
                booking_reference,
                order_id,
                line_code,
                CASE
                    WHEN ship_name = 'AMBER-PETREL'
                        THEN 'AMBER PETREL'
                    WHEN ship_name = 'MOONLIT-PUFFIN'
                        THEN 'MOONLIT PUFFIN'
                    ELSE ship_name
                END AS ship_name,
                ticket_category,
                invoice_note,
                ticket_note,
                sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                transaction_type,
                reporting_period
            FROM cleaned_travel
        ),

        formatted_travel AS (
            SELECT
                sale_date,
                invoice_id,
                customer,
                invoice_timestamp,
                ticket_id,
                payment_method,
                travel_date,
                departure_time,
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(ferry_route, ' - ', '-'),
                            ' -', '-'
                        ),
                        '- ', '-'
                    ),
                    '-', ' - '
                ) AS ferry_route,
                departure_port,
                destination_port,
                booking_reference,
                order_id,
                line_code,
                ship_name,
                ticket_category,
                invoice_note,
                ticket_note,
                sales_partner,
                quantity,
                ticket_price,
                revenue,
                vat,
                port_fee,
                transaction_id,
                transaction_type,
                reporting_period
            FROM standardized_travel
        )

        INSERT INTO silver.travel (
            sale_date,
            invoice_id,
            customer,
            invoice_timestamp,
            ticket_id,
            payment_method,
            travel_date,
            departure_time,
            ferry_route,
            departure_port,
            destination_port,
            booking_reference,
            order_id,
            line_code,
            ship_name,
            ticket_category,
            invoice_note,
            ticket_note,
            sales_partner,
            quantity,
            ticket_price,
            revenue,
            vat,
            port_fee,
            transaction_id,
            transaction_type,
            reporting_period
        )
        SELECT
            sale_date,
            invoice_id,
            customer,
            invoice_timestamp,
            ticket_id,
            payment_method,
            travel_date,
            departure_time,
            ferry_route,
            departure_port,
            destination_port,
            booking_reference,
            order_id,
            line_code,
            ship_name,
            ticket_category,
            invoice_note,
            ticket_note,
            sales_partner,
            quantity,
            ticket_price,
            revenue,
            vat,
            port_fee,
            transaction_id,
            transaction_type,
            reporting_period
        FROM formatted_travel;

        TRUNCATE TABLE silver.boarding;

        WITH cleaned_boarding AS (
            SELECT
                TRIM(REPLACE(
                    UPPER(ferry_route)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ferry_route,
                accessibility_discount,
                agency_adult,
                assisted_travel,
                bicycle,
                child,
                companion,
                complimentary,
                complimentary_extra,
                concession,
                infant_pass,
                onboard_pet,
                parent_and_infant,
                pet,
                promotional_adult,
                promotional_child_a,
                promotional_child_b,
                promotional_fare,
                public_service,
                resident_concession,
                resident_pass,
                standard_adult,
                student,
                toddler,
                passengers,
                ancillary_units,
                total_units,
                vat,
                port_fee,
                revenue,
                reporting_period
            FROM bronze.boarding
        ),

        standardized_boarding AS (
            SELECT
                REPLACE(
                    REPLACE(
                        REPLACE(
                            ferry_route,
                            'BRIAR HAVEN', 'BRIARHAVEN'
                        ),
                        'DUNMERE-QUAY', 'DUNMERE QUAY'
                    ),
                    'EMBER-WICK', 'EMBERWICK'
                ) AS ferry_route,
                accessibility_discount,
                agency_adult,
                assisted_travel,
                bicycle,
                child,
                companion,
                complimentary,
                complimentary_extra,
                concession,
                infant_pass,
                onboard_pet,
                parent_and_infant,
                pet,
                promotional_adult,
                promotional_child_a,
                promotional_child_b,
                promotional_fare,
                public_service,
                resident_concession,
                resident_pass,
                standard_adult,
                student,
                toddler,
                passengers,
                ancillary_units,
                total_units,
                vat,
                port_fee,
                revenue,
                reporting_period
            FROM cleaned_boarding
        ),

        formatted_boarding AS (
            SELECT
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(ferry_route, ' - ', '-'),
                            ' -', '-'
                        ),
                        '- ', '-'
                    ),
                    '-', ' - '
                ) AS ferry_route,

                accessibility_discount,
                agency_adult,
                assisted_travel,
                bicycle,
                child,
                companion,
                complimentary,
                complimentary_extra,
                concession,
                infant_pass,
                onboard_pet,
                parent_and_infant,
                pet,
                promotional_adult,
                promotional_child_a,
                promotional_child_b,
                promotional_fare,
                public_service,
                resident_concession,
                resident_pass,
                standard_adult,
                student,
                toddler,
                passengers,
                ancillary_units,
                total_units,
                vat,
                port_fee,
                revenue,
                reporting_period
            FROM standardized_boarding
        )

        INSERT INTO silver.boarding (
            ferry_route,
            accessibility_discount,
            agency_adult,
            assisted_travel,
            bicycle,
            child,
            companion,
            complimentary,
            complimentary_extra,
            concession,
            infant_pass,
            onboard_pet,
            parent_and_infant,
            pet,
            promotional_adult,
            promotional_child_a,
            promotional_child_b,
            promotional_fare,
            public_service,
            resident_concession,
            resident_pass,
            standard_adult,
            student,
            toddler,
            passengers,
            ancillary_units,
            total_units,
            vat,
            port_fee,
            revenue,
            reporting_period
        )
        SELECT
            ferry_route,
            accessibility_discount,
            agency_adult,
            assisted_travel,
            bicycle,
            child,
            companion,
            complimentary,
            complimentary_extra,
            concession,
            infant_pass,
            onboard_pet,
            parent_and_infant,
            pet,
            promotional_adult,
            promotional_child_a,
            promotional_child_b,
            promotional_fare,
            public_service,
            resident_concession,
            resident_pass,
            standard_adult,
            student,
            toddler,
            passengers,
            ancillary_units,
            total_units,
            vat,
            port_fee,
            revenue,
            reporting_period
        FROM formatted_boarding;

        TRUNCATE TABLE silver.fuel;

        WITH deduplicated_fuel AS (
            SELECT DISTINCT *
            FROM bronze.fuel
        ),

        cleaned_fuel AS (
            SELECT
                invoice_id,
                UPPER(TRIM(invoice_status)) AS invoice_status,
                UPPER(NULLIF(TRIM(customer), '')) AS customer,
                invoice_amount,
                UPPER(TRIM(currency)) AS currency,
                invoice_date,
                due_date,
                payment_terms_days AS payment_terms_days,
                web_order_id,
                purchase_order_id,
                delivery_id,
                delivered_litres,
                delivered_litres_15c,
                delivered_kilograms,
                delivered_pieces,
                TRIM(REPLACE(
                    UPPER(ship_name)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS ship_name,
                TRIM(REPLACE(
                    UPPER(delivery_port)
                        COLLATE Latin1_General_100_BIN2,
                    N'-Á', N''
                )) AS delivery_port,
                loading_date,
                UPPER(TRIM(product_type)) AS product_type,
                unit_price_incl_vat,
                unit_price_excl_vat,
                reporting_period
            FROM deduplicated_fuel
        ),

        standardized_fuel AS (
            SELECT
                invoice_id,
                invoice_status,
                customer,
                invoice_amount,
                currency,
                invoice_date,
                due_date,
                payment_terms_days,
                web_order_id,
                purchase_order_id,
                delivery_id,
                delivered_litres,
                delivered_litres_15c,
                delivered_kilograms,
                delivered_pieces,
                CASE
                    WHEN ship_name = 'AMBER-PETREL'
                        THEN 'AMBER PETREL'
                    WHEN ship_name = 'MOONLIT-PUFFIN'
                        THEN 'MOONLIT PUFFIN'
                    ELSE ship_name
                END AS ship_name,
                CASE
                    WHEN delivery_port = 'BRIAR HAVEN'
                        THEN 'BRIARHAVEN'
                    WHEN delivery_port = 'DUNMERE-QUAY'
                        THEN 'DUNMERE QUAY'
                    WHEN delivery_port = 'EMBER-WICK'
                        THEN 'EMBERWICK'
                    ELSE delivery_port
                END AS delivery_port,
                loading_date,
                product_type,
                unit_price_incl_vat,
                unit_price_excl_vat,
                reporting_period
            FROM cleaned_fuel
        )

        INSERT INTO silver.fuel (
            invoice_id,
            invoice_status,
            customer,
            invoice_amount,
            currency,
            invoice_date,
            due_date,
            payment_terms_days,
            web_order_id,
            purchase_order_id,
            delivery_id,
            delivered_litres,
            delivered_litres_15c,
            delivered_kilograms,
            delivered_pieces,
            ship_name,
            delivery_port,
            loading_date,
            product_type,
            unit_price_incl_vat,
            unit_price_excl_vat,
            reporting_period
        )
        SELECT
            invoice_id,
            invoice_status,
            customer,
            invoice_amount,
            currency,
            invoice_date,
            due_date,
            payment_terms_days,
            web_order_id,
            purchase_order_id,
            delivery_id,
            delivered_litres,
            delivered_litres_15c,
            delivered_kilograms,
            delivered_pieces,
            ship_name,
            delivery_port,
            loading_date,
            product_type,
            unit_price_incl_vat,
            unit_price_excl_vat,
            reporting_period
        FROM standardized_fuel;

        COMMIT TRANSACTION;

        PRINT '========================================';
        PRINT 'Silver Layer loaded successfully.';
        PRINT '========================================';

    END TRY

    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        PRINT '========================================';
        PRINT 'ERROR OCCURRED DURING SILVER LAYER LOAD';
        PRINT ERROR_MESSAGE();
        PRINT '========================================';
        THROW;
    END CATCH;
END;
GO
