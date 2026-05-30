#Финальный проект. Блок SQL

#Используя данные таблиц customer_info.xlsx (информация о клиентах) и transactions_info.xlsx (информация о транзакциях за период с 01.06.2015 по 01.06.2016), 
#нужно вывести:

CREATE DATABASE customer_transactions;
USE customer_transactions;

CREATE TABLE customer_info (
    id_client INT,
    total_amount DECIMAL (12,2),
    gender VARCHAR(5),
    age INT,
    count_city INT,
    response_communication INT,
    communication_3month INT,
    tenure INT
    );
    
   CREATE TABLE transaction_info (
    date_new DATE,
    id_check INT,
    id_client INT,
    count_products INT,
    sum_payment DECIMAL(12,2)
    ); 

SELECT * FROM customer_info;
SELECT * FROM transaction_info;

#1) список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, 
#средний чек за период с 01.06.2015 по 01.06.2016,средняя сумма покупок за месяц, количество всех операций по клиенту за период;

WITH monthly_activity AS (
     SELECT 
          id_client,
          DATE_FORMAT(date_new, "%Y-%m") AS YM
	 FROM transaction_info
     WHERE date_new BETWEEN "2015-06-01" AND "2016-06-01"
     GROUP BY id_client, YM
),
clients_12_months AS (
	SELECT 
         id_client
    FROM monthly_activity
    GROUP BY id_client
    HAVING COUNT(DISTINCT ym) = 12
)
SELECT
     t.id_client,
     AVG(t.sum_payment) AS avg_check,
     SUM(t.sum_payment) / 12 AS avg_monthly_amount,
     COUNT(DISTINCT t.id_check) AS total_operations
FROM transaction_info t
JOIN clients_12_months c
    ON t.id_client = c.id_client
WHERE t.date_new BETWEEN "2015-06-01" AND "2016-06-01"
GROUP BY t.id_client;

#2) информацию в разрезе месяцев:
#a) средняя сумма чека в месяц;

SELECT
     DATE_FORMAT(date_new, "%Y-%m") AS month,
     AVG(sum_payment) as AVG_check
FROM transaction_info
GROUP BY month
ORDER BY month;
     
#b) среднее количество операций в месяц;

SELECT
     DATE_FORMAT(date_new, "%Y-%m") AS month,
     COUNT(id_check) as total_operations
FROM transaction_info
GROUP BY month
ORDER BY month;

#c) среднее количество клиентов, которые совершали операции;

SELECT
     DATE_FORMAT(date_new, "%Y-%m") AS month,
     COUNT(DISTINCT id_client) as tactive_clients
FROM transaction_info
GROUP BY month
ORDER BY month;

#d) долю от общего количества операций за год и долю в месяц от общей суммы операций;

WITH monthly_stats AS (
    SELECT
		DATE_FORMAT(date_new, "%Y-%m") AS month,
        COUNT(id_check) AS month_ops,
        SUM(sum_payment) AS month_sum
	FROM transaction_info
    WHERE date_new BETWEEN "2015-06-01" AND "2016-0-01"
    GROUP BY month
),
year_total AS (
     SELECT
          COUNT(id_check) AS total_ops,
          SUM(sum_payment) AS total_SUM
	 FROM transaction_info
     WHERE date_new BETWEEN "2015-06-01" AND "2016-0-01"
)
SELECT
      m.month,
      m.month_ops,
      m.month_sum,
     
      m.month_ops / y.total_ops AS ops_share,
      m.month_sum / y.total_sum AS sum_share
FROM monthly_stats m
CROSS JOIN year_total y
ORDER BY m.month;

#e) вывести % соотношение M/F/NA в каждом месяце с их долей затрат;

    SELECT
		 DATE_FORMAT(t.date_new, "%Y-%m") AS month,
         c.gender,
         COUNT(DISTINCT t.id_client) * 100.0
             / SUM(count(distinct t.id_client)) OVER (partition by date_format(t.date_new, "%Y-%m"))
             AS client_share,
		 SUM(t.sum_payment) * 100.0
             / sum(sum(t.sum_payment)) over (partition by date_format(t.date_new, "%Y-%m"))
			 AS spend_share
	FROM transaction_info T
    JOIN customer_info C
         ON t.id_client = c.id_client 
    GROUP BY month, c.gender
    ORDER BY month, c.gender;
             
#3)возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, 
#с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.

SELECT
     CASE 
	     WHEN age IS null then "NA"
         WHEN age < 20 then "0-19"
         WHEN age < 30 then "20-29"
         WHEN age < 40 then "30-39"
         WHEN age < 50 then "40-49"
         WHEN age < 60 then "50-59"
         ELSE "60+"
	END AS age_group,
    SUM(t.sum_payment) AS total_amount,
    COUNT(t.id_check) AS operations_count
FROM transaction_info t
JOIN customer_info c
    ON t.id_client = c.id_client
GROUP BY  age_group
ORDER BY age_group;


SELECT
     CONCAT(YEAR(t.date_new), "-Q", QUARTER(t.date_new)) AS quarter_data,
     CASE 
	     WHEN age IS null then "NA"
         WHEN age < 20 then "0-19"
         WHEN age < 30 then "20-29"
         WHEN age < 40 then "30-39"
         WHEN age < 50 then "40-49"
         WHEN age < 60 then "50-59"
         ELSE "60+"
	END AS age_group,
    AVG(t.sum_payment) AS avg_check,
    COUNT(t.id_check) AS operations_count,
	SUM(t.sum_payment) * 100.0
        / SUM(SUM(t.sum_payment)) OVER (PARTITION BY CONCAT(YEAR(t.date_new), "-Q", QUARTER(t.date_new)))
        AS revenue_share
FROM transaction_info t
JOIN customer_info c
    ON t.id_client = c.id_client
GROUP BY quarter_data, age_group
ORDER BY quarter_data, age_group;