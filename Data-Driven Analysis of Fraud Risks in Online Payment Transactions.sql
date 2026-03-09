create database SQL_Project_1;
use SQL_Project_1;
select *
from PRD_1;

-- to view the structure
describe PRD_1;

select *
from PRD_1
limit 10;
select count(*) as total_rows
from PRD_1;
SELECT 
SUM(step IS NULL) AS step_nulls,
SUM(type IS NULL) AS type_nulls,
SUM(amount IS NULL) AS amount_nulls,
SUM(nameOrig IS NULL) AS nameOrig_nulls,
SUM(oldbalanceOrg IS NULL) AS oldbalanceOrg_nulls,
SUM(newbalanceOrig IS NULL) AS newbalanceOrig_nulls,
SUM(nameDest IS NULL) AS nameDest_nulls,
SUM(oldbalanceDest IS NULL) AS oldbalanceDest_nulls,
SUM(newbalanceDest IS NULL) AS newbalanceDest_nulls,
SUM(isFraud IS NULL) AS isFraud_nulls,
SUM(isFlaggedFraud IS NULL) AS isFlaggedFraud_nulls
FROM PRD_1;


create table payments_clean as 
select *
from PRD_1;

select count(*)
from payments_clean;

select count(*) as null_or_negative_amounts
from payments_clean
where amount <=0;

select count(*) as balance_mismatch
from payments_clean
where oldbalanceorg-amount!= newbalanceOrig
and oldbalanceOrg !=0;

select type, count(*) as total_transactions
from payments_clean
group by type
order by total_transactions desc;

select type, round(sum(amount),2) as total_amount
from payments_clean
group by type
order by total_amount desc;

select isfraud, count(*) as total
from payments_clean
group by isfraud;

select  type, sum(isFraud) as fraud_transactions,
count(*) as total_transactions,
round(sum(isFraud)/count(*)*100,2) as fraud_rate_percent
from payments_clean
group by type
order by  fraud_rate_percent desc;

-- Fraud distribution by amount range
select 
case
when amount <1000 then 'low(<1k)'
when amount between 1000 and 10000 then 'medium(1k-10k)'
when amount between 10000 and 100000 then 'high(10k-100k)'
else 'very_high(>100k)'
end as amount_range,
count(*) as fraud_cases
from payments_clean
where isfraud= 1
group by amount_range
order by fraud_cases desc;

/*top fraudulant origin accounts*/
select nameOrig, count(*) as fraud_count
from payments_clean
where isFraud= 1
group by nameOrig
order by fraud_count desc
limit 10;

/*fraud occurances by hour*/
select step, count(*) as fraud_cases
from payments_clean
where isfraud= 1
group by step
order by fraud_cases desc
limit 10;

/*Adding balance mismatch flag*/
alter table payments_clean
add balance_mismatch_flag int;

/*Updating the flag*/
set sql_safe_updates=0;
update payments_clean
set balance_mismatch_flag = 
case 
when oldbalanceOrg-amount != newbalanceOrig
and oldbalanceOrg != 0
then 1 
else 0
end;

/*checking number of mismatches*/
select balance_mismatch_flag, count(*)
from payments_clean
group by balance_mismatch_flag;

/*running total per account*/
select nameorig, step, amount,
sum(amount) over(
partition by nameorig 
order by step) as running_total
from payments_clean
order by step, amount
limit 50;


/*ranking largest transactions per account*/
select 
nameorig, amount,
rank() over(partition by nameorig
order by amount desc) as RT
from payments_clean
limit 50;

/*creating final reporting views*/
create view fraud_summary_by_type as 
select type, count(*) as total_transactions,
sum(isfraud) as fraud_transactions,
round(sum(isfraud)/count(*)*100,2) as fraud_rate_percent
from payments_clean
group by type;



