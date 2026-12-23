{#-
    Uses map_party_source_identity directly. The Salesforce-to-RNA link is an
    intermediate mapping, and a curated copy would only pass it through.
-#}
with converted_leads as (

    select
        lead_id,
        lead_source,
        owner_id,
        converted_account_id,
        converted_opportunity_id,
        created_at::date as lead_created_date,
        converted_date

    from {{ ref('stg_salesforce__lead') }}

    where is_converted
        and not is_deleted

),

opportunities as (

    select
        opportunity_id,
        is_won,
        iff(is_won, close_date, null) as won_date

    from {{ ref('fct_opportunities') }}

),

account_mappings as (

    select
        source_record_id as salesforce_account_id,
        rna_customer_id

    from {{ ref('map_party_source_identity') }}

    where source_system = 'SALESFORCE'
        and source_record_type = 'ACCOUNT'
        and rna_customer_id is not null
        and {{ is_effective() }}

),

-- Only accounts opened after the lead count as an outcome of the lead. An
-- existing customer can come back through Salesforce for a second product.
first_accounts as (

    select
        converted_leads.lead_id,
        min(financial_accounts.open_date) as first_account_open_date,
        min_by(financial_accounts.product_family, financial_accounts.open_date) as first_product_family

    from converted_leads
    inner join account_mappings
        on converted_leads.converted_account_id = account_mappings.salesforce_account_id
    inner join {{ ref('dim_financial_accounts') }} as financial_accounts
        on account_mappings.rna_customer_id = financial_accounts.primary_customer_id
            and converted_leads.lead_created_date <= financial_accounts.open_date
    group by converted_leads.lead_id

)

select
    converted_leads.lead_id,
    converted_leads.lead_source,
    users.user_name as lead_owner_name,
    converted_leads.converted_account_id as salesforce_account_id,
    converted_leads.converted_opportunity_id as opportunity_id,
    account_mappings.rna_customer_id,
    converted_leads.lead_created_date,
    converted_leads.converted_date,
    opportunities.won_date,
    first_accounts.first_account_open_date,
    first_accounts.first_product_family,
    datediff(day, converted_leads.lead_created_date, converted_leads.converted_date) as days_lead_to_conversion,
    datediff(day, converted_leads.lead_created_date, first_accounts.first_account_open_date)
        as days_lead_to_first_account,
    case
        when first_accounts.first_account_open_date is not null then 'BOOKED'
        when account_mappings.rna_customer_id is not null then 'MATCHED_NO_NEW_ACCOUNT'
        when opportunities.is_won then 'WON_UNMATCHED'
        else 'IN_PROGRESS'
    end as acquisition_status

from converted_leads
left join opportunities
    on converted_leads.converted_opportunity_id = opportunities.opportunity_id
left join account_mappings
    on converted_leads.converted_account_id = account_mappings.salesforce_account_id
left join first_accounts
    on converted_leads.lead_id = first_accounts.lead_id
left join {{ ref('dim_salesforce_users') }} as users
    on converted_leads.owner_id = users.user_id
