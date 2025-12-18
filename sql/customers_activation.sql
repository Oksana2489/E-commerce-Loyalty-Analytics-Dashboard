SELECT 
ci.city_name, 
count(distinct c.customer_id) as total_customers,
count(distinct t.customer_id) as active_customers,
round(count(distinct t.customer_id)/count(distinct c.customer_id), 2) as activation_rate
FROM `crack-descent-459112-m1.ecommerce_loyalty.customers` c
left join `crack-descent-459112-m1.ecommerce_loyalty.cities` ci on ci.city_id  = cast(c.city_id as string)
left join `crack-descent-459112-m1.ecommerce_loyalty.transactions` t on t.customer_id = c.customer_id
group by ci.city_name
order by activation_rate desc;

with transactions_per_customer as(
SELECT 
customer_id,
count(transaction_id) as transactions_cnt
FROM `crack-descent-459112-m1.ecommerce_loyalty.transactions`
group by customer_id)
select 
count(distinct(customer_id)) as active_customers,
countif(transactions_cnt = 1) as one_time_customers,
countif(transactions_cnt > 1) as repeat_customers,
round(countif(transactions_cnt > 1)/count(distinct(customer_id)),2) as repeat_rate
from transactions_per_customer;

with coupon_used as(
select 
coupon_name,
case when burn_date is not null then 1 else 0 end as is_used
from `crack-descent-459112-m1.ecommerce_loyalty.transactions`)
select
count(coupon_name) as total_coupon,
countif(is_used = 1) as used_coupon,
countif(is_used = 0) as unused_coupon,
round(countif(is_used = 1)/count(coupon_name),2) as coupon_rate
from coupon_used;

with merchant_metrics as (
select
m.merchant_name,
count(t.transaction_id) as transactions
from `crack-descent-459112-m1.ecommerce_loyalty.transactions` t
left join `crack-descent-459112-m1.ecommerce_loyalty.branches` b on t.branch_id = b.branch_id
left join `crack-descent-459112-m1.ecommerce_loyalty.merchants` m on b.merchant_id = m.merchant_id
group by m.merchant_name),
ranked_merchants as (
select
merchant_name,
transactions,
sum(transactions) over() as total_transactions,
sum(transactions) over(order by transactions desc) as cumulative_transactions
from merchant_metrics)
select
merchant_name,
transactions,
round(cumulative_transactions / total_transactions, 2) as cumulative_share
from ranked_merchants
order by transactions desc;
