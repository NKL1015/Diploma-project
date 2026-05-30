# Тестовое задание

CREATE DATABASE IF NOT EXISTS Finalproject8;
USE Finalproject8;

CREATE TABLE data_auditory (
   date DATE,
   user_id varchar(100),
   view_adverts INT,
   PRIMARY KEY (date, user_id)
);

drop table data_auditory;
select * from data_auditory;


#1. Во вкладке "Данные об аудитории" информация о пользователях, посетивших наше приложение в ноябре. Чему равен MAU продукта? 

select count(distinct user_id)
from data_auditory
where date between "2023-11-01" and "2023-11-30";


#2. Используя вкладку "Данные об аудитории", посчитайте, чему будет равен DAU

select AVG(daily_users)
from (
     select date,
            count(distinct user_id) as daily_users
	 from data_auditory
     group by date
) t;

#3. Используя вкладку "Данные об аудитории", посчитайте, чему будет равен retention первого дня у пользователей, пришедших в продукт 1 ноября 

select distinct user_id
from data_auditory
where date = "2023-11-01";

 select distinct user_id
from data_auditory
where date = "2023-11-02"; 
  
  with day1 as (
      select distinct user_id
      from data_auditory
      where date = "2023-11-01"
),

 day2 as (
	 select distinct user_id
     from data_auditory
     where date = "2023-11-02"
)

select
     count(day2.user_id) * 100.0 /
     count(day1.user_id) as retention_d1
from day1
left join day2
on day1.user_id = day2.user_id;

  
#5 Во вкладке "Данные об аудитории" есть информация о том, сколько объявлений посмотрел каждый пользователь (view_adverts). 
#Посчитайте пользовательскую конверсию в просмотр объявления за ноябрь? 

select 
count(DISTINCT CASE WHEN  view_adverts > 0 then user_id end) /
count(DISTINCT user_id) * 100 as conversion
from data_auditory;


#6. Используя информацию из вкладки "Данные об аудитории", посчитайте среднее кол-во просмотренных объявлений на пользователя в ноябре.

select sum(view_adverts) / count(distinct user_id)
from data_auditory;


#9. По датасету с листерами посчитайте средний доход на пользователя

CREATE TABLE listers (
   user_id INT,
   date DATE,
   cnt_adverts INT,
   age INT,
   cnt_contacts INT,
   revenue INT,
   PRIMARY KEY (date, user_id)
);

drop table listers;
select * from listers;

select
     round(avg(revenue), 2) as avg_revenue
from listers;
#(duplicate user_id)
select
     round(sum(revenue) / count(distinct user_id), 2) as avg_revenue
from listers;

#10. По датасету с листерами посчитайте медиану возраста пользователя

select AVG(age) as median_age
from (
     select age
     from listers
     order by age
     LIMIT 2 - (select count(*) from listers) % 2
     offset (select (count(*) - 1) / 2 from listers)
) as sub;



