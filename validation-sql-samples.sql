-- ============================================================================
-- Master Data Validation Checks — Customer / Material / Pricing
-- Poojitha Krishna Jonnalagadda — Senior SAP Functional Consultant (SD/MM/PP)
--
-- DEMONSTRATION SAMPLE: These checks are written against a generic staging
-- schema (customer_master, material_master, pricing_conditions, ...) of the
-- kind I use when validating data extracts before an SAP load and reconciling
-- after it. Table and field names are illustrative, not any client's system.
--
-- How I use them: run before a mock load to cleanse, run again after the load
-- to prove the counts and quality match. Every check should return 0 rows
-- (or a count of 0) before sign-off.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- CHECK 1: Duplicate customers on natural key (name + postal code + country)
-- Why: duplicates loaded from legacy extracts split order history and credit
-- exposure across two customer numbers and are painful to merge post-go-live.
-- ----------------------------------------------------------------------------
SELECT  UPPER(name)        AS customer_name,
        postal_code,
        country_code,
        COUNT(*)           AS duplicate_count
FROM    customer_master
GROUP BY UPPER(name), postal_code, country_code
HAVING  COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- ----------------------------------------------------------------------------
-- CHECK 2: Customers missing mandatory fields
-- Why: a blank payment term, tax number or partner role saves fine in staging
-- and then blocks sales orders with an incompletion log in production.
-- ----------------------------------------------------------------------------
SELECT  customer_id,
        name,
        CASE WHEN payment_terms IS NULL OR payment_terms = '' THEN 'payment_terms ' END ||
        CASE WHEN tax_number    IS NULL OR tax_number    = '' THEN 'tax_number '    END ||
        CASE WHEN country_code  IS NULL OR country_code  = '' THEN 'country_code '  END ||
        CASE WHEN email         IS NULL OR email         = '' THEN 'email'          END
                             AS missing_fields
FROM    customer_master
WHERE   payment_terms IS NULL OR payment_terms = ''
   OR   tax_number    IS NULL OR tax_number    = ''
   OR   country_code  IS NULL OR country_code  = ''
   OR   email         IS NULL OR email         = '';


-- ----------------------------------------------------------------------------
-- CHECK 3: Orphan sales-area records (customer sales data with no customer)
-- Why: a sales-area row whose customer failed to load leaves a customer that
-- "exists" in reports but cannot be ordered against in that sales area.
-- ----------------------------------------------------------------------------
SELECT  sa.customer_id,
        sa.sales_org,
        sa.distribution_channel,
        sa.division
FROM    customer_sales_area sa
LEFT JOIN customer_master cm
       ON cm.customer_id = sa.customer_id
WHERE   cm.customer_id IS NULL;


-- ----------------------------------------------------------------------------
-- CHECK 4: Customers with no sales-area assignment at all
-- Why: the mirror of Check 3 — a customer loaded at general level only will
-- not be selectable on a sales order for any sales organisation.
-- ----------------------------------------------------------------------------
SELECT  cm.customer_id,
        cm.name,
        cm.country_code
FROM    customer_master cm
LEFT JOIN customer_sales_area sa
       ON sa.customer_id = cm.customer_id
WHERE   sa.customer_id IS NULL;


-- ----------------------------------------------------------------------------
-- CHECK 5: Duplicate materials on material number + plant
-- Why: duplicate plant-level records cause inconsistent valuation and
-- availability results between plants after go-live.
-- ----------------------------------------------------------------------------
SELECT  material_number,
        plant,
        COUNT(*) AS duplicate_count
FROM    material_plant
GROUP BY material_number, plant
HAVING  COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- ----------------------------------------------------------------------------
-- CHECK 6: Materials missing a sales view for an active sales organisation
-- Why: a material with plant data but no sales view cannot be sold — the
-- sales order fails with "material not maintained for sales org".
-- ----------------------------------------------------------------------------
SELECT  mm.material_number,
        mm.description,
        so.sales_org
FROM    material_master mm
CROSS JOIN (SELECT DISTINCT sales_org FROM customer_sales_area) so
LEFT JOIN material_sales ms
       ON ms.material_number = mm.material_number
      AND ms.sales_org       = so.sales_org
WHERE   ms.material_number IS NULL
  AND   mm.material_type IN ('FERT', 'HAWA', 'HALB');  -- saleable types only


-- ----------------------------------------------------------------------------
-- CHECK 7: Materials with missing unit-of-measure conversion
-- Why: orders captured in cases against stock held in eaches (or the reverse)
-- fail at goods issue when no conversion factor was loaded.
-- ----------------------------------------------------------------------------
SELECT  material_number,
        description,
        base_uom
FROM    material_master
WHERE   sales_uom IS NOT NULL
  AND   sales_uom <> base_uom
  AND   (uom_conversion_factor IS NULL OR uom_conversion_factor <= 0);


-- ----------------------------------------------------------------------------
-- CHECK 8: Pricing condition gaps — active materials with no valid price
-- Why: the single most common cause of zero-priced order lines. Every active,
-- saleable material needs a price condition valid on the check date for each
-- sales organisation it is sold in.
-- ----------------------------------------------------------------------------
SELECT  mm.material_number,
        mm.description,
        so.sales_org
FROM    material_master mm
CROSS JOIN (SELECT DISTINCT sales_org FROM customer_sales_area) so
LEFT JOIN pricing_conditions pc
       ON pc.material_number = mm.material_number
      AND pc.sales_org       = so.sales_org
      AND pc.condition_type  = 'PR00'
      AND CURRENT_DATE BETWEEN pc.valid_from AND pc.valid_to
WHERE   pc.material_number IS NULL
  AND   mm.status = 'ACTIVE';


-- ----------------------------------------------------------------------------
-- CHECK 9: Overlapping pricing condition validity periods
-- Why: two PR00 records valid at the same time for the same material and
-- sales org make the pulled price non-deterministic between orders.
-- ----------------------------------------------------------------------------
SELECT  a.material_number,
        a.sales_org,
        a.valid_from AS from_a,
        a.valid_to   AS to_a,
        b.valid_from AS from_b,
        b.valid_to   AS to_b
FROM    pricing_conditions a
JOIN    pricing_conditions b
  ON    b.material_number = a.material_number
  AND   b.sales_org       = a.sales_org
  AND   b.condition_type  = a.condition_type
  AND   b.condition_id    > a.condition_id
WHERE   a.condition_type = 'PR00'
  AND   a.valid_from <= b.valid_to
  AND   b.valid_from <= a.valid_to;


-- ----------------------------------------------------------------------------
-- CHECK 10: Reconciliation counts — source vs loaded, by object and plant
-- Why: the cutover sign-off number. Loaded counts must equal source counts
-- minus the records the business agreed to exclude, per object, per plant.
-- I run this after every mock load and the final load.
-- ----------------------------------------------------------------------------
SELECT  'CUSTOMER' AS data_object,
        source_count,
        loaded_count,
        excluded_count,
        source_count - excluded_count - loaded_count AS variance  -- must be 0
FROM    load_reconciliation
WHERE   data_object = 'CUSTOMER'

UNION ALL

SELECT  'MATERIAL',
        source_count,
        loaded_count,
        excluded_count,
        source_count - excluded_count - loaded_count
FROM    load_reconciliation
WHERE   data_object = 'MATERIAL'

UNION ALL

SELECT  'PRICING',
        source_count,
        loaded_count,
        excluded_count,
        source_count - excluded_count - loaded_count
FROM    load_reconciliation
WHERE   data_object = 'PRICING';
