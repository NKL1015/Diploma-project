# тестовое задание номе 8

#Во вкладке "Данные АБ-тестов" результаты трех несвязанных АБ тестов для ARPU (общая выручка/общее количество пользователей).
#Посмотрите на результаты тестов и интерпретируйте их. Напишите значения p-value, которые вы получили.
#Подготовьте выводы и рекомендации. 

#experiment_num - номер эксперимента
#experiment_group - группа, в которую попал пользователь
#user_id - id пользователя
#revenue - выручка

CREATE DATABASE IF NOT EXISTS Finalproject8;
USE Finalproject8;

CREATE TABLE AB_test (
   experiment_num INT AUTO_INCREMENT PRIMARY KEY,
   experiment_group VARCHAR(100),
   user_id INT,
   revenue INT
);
select * from AB_test;

# проверка кол-ва экспеиментов и баланса SRM
  select distinct experiment_num
  from ab_test;
  
  select 
  experiment_num
  experiment_group,
  count(DISTINCT user_id) as users
  from ab_test
  group by experiment_num, experiment_group
  order by experiment_num;
  
  #расчет ARPU 
  select 
  experiment_num
  experiment_group,
  count(DISTINCT user_id) as users,
  sum(revenue) as total_revenue,
  sum(revenue) / count(distinct user_id) as ARPU
  from ab_test
  group by experiment_num, experiment_group
  order by experiment_num;

#расчет uplift

with arpu_calc as (
select
	experiment_num,
	experiment_group,
	count(distinct user_id) as users,
	sum(revenue) as total_revenue,
	sum(revenue) / count(distinct user_id) as ARPU
from ab_test
group by experiment_num, experiment_group
)
select
     c.experiment_num,
     c.ARPU AS arpu_control,
     t.ARPU AS arpu_test,
     (t.ARPU - c.ARPU) as absolute_diff,
     ((t.ARPU - c.ARPU) / c.ARPU) * 100 as uplift_percent
     from arpu_calc c
     join arpu_calc t
	      on c.experiment_num = t.experiment_num
	where c.experiment_group = "control"
    and t.experiment_group = "test"
    order by c.experiment_num;
    
    select distinct experiment_group
    from ab_test;
    

select
     c.experiment_num,
     c.ARPU AS arpu_control,
     t.ARPU AS arpu_test,
     (t.ARPU - c.ARPU) as absolute_diff,
     ((t.ARPU - c.ARPU) / c.ARPU) * 100 as uplift_percent
     from 
     (
     select 
          experiment_num,
          sum(revenue) / count(distinct user_id) as ARPU
	from ab_test
    where lower(trim(experiment_group)) = "control"
    group by experiment_num
) c
join
(
select
     experiment_num,
     sum(revenue) / count(distinct user_id) as ARPU
     from ab_test
     where lower(trim(experiment_group)) = "test"
     group by experiment_num
) t
on c.experiment_num = t.experiment_num;

#uplift separate 

select experiment_num,
	   sum(revenue) / count(distinct user_id) 
	from ab_test
    where experiment_group = "control"
    group by experiment_num;
    
select experiment_num,
	   sum(revenue) / count(distinct user_id) 
	from ab_test
    where experiment_group = "test"
    group by experiment_num;
    
    #распределение revenue
    
select
      experiment_num,
      experiment_group,
      count(*) as total_rows,
      sum(case when revenue = 0 then 1 else 0 end) as zero_revenue_user,
      sum(case when revenue = 0 then 1 else 0 end) / count(*) * 100 as zero_percent
from ab_test
group by experiment_num, experiment_group
order by experiment_num;
	   
#t-test

select
      experiment_num,
      experiment_group,
      count(revenue) as n,
      avg(revenue) as mean,
      STDDEV_SAMP(revenue) as stddev
from ab_test
group by experiment_num, experiment_group
order by experiment_num;