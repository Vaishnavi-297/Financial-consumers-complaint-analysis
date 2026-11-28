Use projects;
SELECT count(*) from consumer_complaints;
DESCRIBE consumer_complaints;

ALTER TABLE consumer_complaints RENAME COLUMN `ï»¿Complaint ID` TO customer_id;
ALTER TABLE consumer_complaints RENAME COLUMN `submitted_viia` TO submitted_via;
ALTER TABLE consumer_complaints RENAME COLUMN `Date submitted` TO date_submitted;
ALTER TABLE consumer_complaints RENAME COLUMN `Date received` TO date_received;
ALTER TABLE consumer_complaints RENAME COLUMN `Sub-issue` TO sub_issue;
ALTER TABLE consumer_complaints RENAME COLUMN `Company public response` TO co_public_response ;
ALTER TABLE consumer_complaints RENAME COLUMN `Company response to consumer` TO co_resp_to_consumer;
ALTER TABLE consumer_complaints RENAME COLUMN `Timely response?` TO timely_response;
ALTER TABLE consumer_complaints RENAME COLUMN `Sub-product` TO sub_product;

ALTER TABLE consumer_complaints MODIFY COLUMN submitted_via VARCHAR(20);
ALTER TABLE consumer_complaints MODIFY COLUMN date_submitted DATE;
ALTER TABLE consumer_complaints MODIFY COLUMN date_received DATE;
ALTER TABLE consumer_complaints MODIFY COLUMN state VARCHAR(20);
ALTER TABLE consumer_complaints MODIFY COLUMN Product VARCHAR(100);
ALTER TABLE consumer_complaints MODIFY COLUMN sub_product VARCHAR(100);
ALTER TABLE consumer_complaints MODIFY COLUMN Issue VARCHAR(100);
ALTER TABLE consumer_complaints MODIFY COLUMN sub_issue VARCHAR(100);
ALTER TABLE consumer_complaints MODIFY COLUMN co_public_response VARCHAR(200);
ALTER TABLE consumer_complaints MODIFY COLUMN co_resp_to_consumer VARCHAR(100);
ALTER TABLE consumer_complaints MODIFY COLUMN timely_response VARCHAR(20);

-- category 1 : Overview

-- 1.total_no_of_complaints rec?
SELECT COUNT(*) AS total_complaints FROM consumer_complaints;

-- --2. How many unique customers have submitted complaints?
SELECT COUNT(DISTINCT customer_id) FROM consumer_complaints;

-- 3. How many complaints were submitted through each channel?
SELECT submitted_via , count(*) as no_of_complaints from consumer_complaints group by submitted_via;

-- 4. 	Which states have reported the highest number of complaints?
SELECT state , count(*) as no_of_complaints_per_state from consumer_complaints group by state ORDER BY count(*) DESC LIMIT 5;

-- 5. What percentage of total complaints does each state contribute?
WITH a AS (SELECT state , count(*) as no_of_complaints_per_state from consumer_complaints group by state),
b AS (SELECT count(*) as total_complaints from consumer_complaints)
SELECT state , ((no_of_complaints_per_state/total_complaints)*100) as complaint_percentage from a , b ORDER BY complaint_percentage DESC;

-- Category 2: Time-Based Analysis

-- 6. 	How many complaints were received each year?
SELECT COUNT(*) AS Total_complaints_peryear, year(date_submitted) as submission_year from consumer_complaints GROUP BY YEAR(date_submitted) ;

-- 7. How many complaints were received each month?
sELECT COUNT(*) AS Total_complaints_per_month, monthname(date_submitted) as submission_month from consumer_complaints GROUP BY month(date_submitted) , monthname(date_submitted) order BY MONTH(date_submitted);

-- 	8. Which month has the highest number of complaints?
SELECT monthname(date_submitted) as months, count(*) as no_of_complaints_per_month from consumer_complaints group by months  ORDER BY count(*) DESC LIMIT 1;

-- 9. Are there any seasonal patterns in complaints?(month wise trend across different years)
SELECT MONTH(date_submitted) as month , year(date_submitted) as date , Count(*) as total_complaints FROM consumer_complaints group by month(date_submitted), year(date_submitted) ;
	
-- 10. How have complaints changed compared to the previous year?
WITH a as (SELECT COUNT(*) AS total_complaints , year(date_submitted) as complaint_year from consumer_complaints GROUP BY year(date_submitted))
SELECT total_complaints, complaint_year , LAG(total_complaints , 1) over (order by complaint_year) as previous_year_complaints from a ;

-- 	11. Which year recorded the highest number of complaints?
SELECT COUNT(*)  AS total_complaints , year(date_submitted) from consumer_complaints GROUP BY year(date_submitted) ORDER BY total_complaints DESC LIMIT  1;

-- Category 3: Product & Issue Analysis--12	Which financial product receives the highest complaints? 

SELECT Product ,  COUNT(*) AS total_products from consumer_complaints GROUP BY Product ORDER BY COUNT(Product) DESC LIMIT 1 ;

-- 13	What percentage of complaints does each product contribute?
WITH a as (SELECT count(*) as total_complaints from consumer_complaints),
b as ( SELECT Product , COUNT(*) AS total_products from consumer_complaints group by Product)
SELECT  Product , ROUND((total_products*100/total_complaints ),2) AS consumer_percentage from a, b;

-- 14	Which sub-products receive the most complaints?	--->   Sub-product-wise count
SELECT sub_product ,  COUNT(*) AS total_subproducts FROM consumer_complaints GROUP BY sub_product ORDER BY total_subproducts  DESC LIMIT 1 ;

-- 15	What are the most common issues reported by consumers?  ------>	Issue-wise complaint count            
SELECT Issue ,Product , count(*) as no_of_issues from consumer_complaints GROUP BY Product , Issue ORDER BY no_of_issues DESC;

-- 16	Which issues are most common for each product?	Product and issue combinations                        
SELECT Product , COUNT(Issue) as no_of_issues from consumer_complaints GROUP BY Product Order by no_of_issues DESC LIMIT 5;

-- 17	Which product has the highest number of different issues?	Distinct issue count by product
SELECT Product , COUNT(distinct Issue) as different_issues from consumer_complaints GROUP BY Product ORDER BY different_issues DESC;

-- Category 4: Company Response & Resolution Analysis . 

-- 18	What are the different types of company responses? ->	Response-wise complaint count
SELECT  COUNT(*) AS total_complaints , co_resp_to_consumer from consumer_complaints  GROUP BY co_resp_to_consumer;

-- 19	Which response type is most common?	------> Most frequent response
SELECT co_resp_to_consumer , count(co_resp_to_consumer) as no_of_responses from consumer_complaints GROUP BY co_resp_to_consumer ORDER BY no_of_responses DESC LIMIT 1 ;

-- 20	How many complaints were closed with monetary relief?	Monetary relief count
SELECT COUNT(co_resp_to_consumer) FROM consumer_complaints WHERE co_resp_to_consumer = "Closed with monetary relief" ;

-- 21	How many complaints were closed with explanation?	Explanation count
SELECT COUNT(co_resp_to_consumer) FROM consumer_complaints WHERE co_resp_to_consumer = "Closed with explanation" ;
                           
-- 22.  How many complaints were closed without a specified relief type?
SELECT DISTINCT co_resp_to_consumer                                                                                                                    
FROM consumer_complaints;

SELECT COUNT(*) AS closed_count FROM consumer_complaints WHERE co_resp_to_consumer = 'Closed' ;

-- non-monetary relief:
SELECT COUNT(*) AS non_monetary_relief FROM consumer_complaints WHERE co_resp_to_consumer = 'Closed with non-monetary relief';

-- 23	What percentage of complaints resulted in monetary relief?	Monetary relief percentage
WITH a as(SELECT count(*) as total_responses FROM consumer_complaints ) , b as (SELECT count(*) as monetary_relief FROM consumer_complaints WHERE co_resp_to_consumer  = 'Closed with monetary relief') 
SELECT   ROUND((monetary_relief*100/total_responses),2) as	Monetary_relief_percentage FROM a , b ;

-- Category 5: Timely vs Untimely Responses            
--  24	How many complaints received timely responses?	Timely response count
SELECT COUNT(*) FROM consumer_complaints WHERE timely_response = "Yes"; 

-- 25	How many complaints received untimely responses?	Untimely response count       
SELECT COUNT(*) FROM consumer_complaints WHERE timely_response = "No";      
               
-- 26	What is the timely response percentage?	Timely response rate
WITH a as (SELECT year(date_submitted) as submission_year , COUNT(*) AS timely_resp FROM consumer_complaints WHERE timely_response = "Yes" group by submission_year) ,
b as (SELECT year(date_submitted) as submission_year ,COUNT(timely_response) AS total_resp FROM consumer_complaints group by submission_year) 
SELECT submission_year , round(((timely_resp*100) / total_resp),2) as timely_resp_percentage FROM a inner join b using (submission_year) ORDER BY submission_year ASC;


-- 27	Which products have the highest untimely responses?	Product-wise untimely count
SELECT Product , count(*) as late_resp FROM consumer_complaints WHERE timely_response = "No" group by Product ORDER BY late_resp DESC LIMIT 5 ;

-- 28	Which issues experience the most response delays?	Issue-wise untimely count
SELECT Issue , count(*) as Late_responses FROM consumer_complaints WHERE timely_response = "No" GROUP BY Issue ORDER BY Late_responses DESC limit 5;

-- 29	Has the timely response rate improved over the years?	Year-wise timely response rate                                                            ***********imp*************
WITH a as (SELECT year(date_submitted) as complaint_year, count(*) as total_responses from consumer_complaints GROUP BY year(date_submitted) ) , 
b as(SELECT year(date_submitted) as complaint_year, COUNT(CASE WHEN timely_response = "Yes" THEN 1 end ) as timely_responses from consumer_complaints GROUP BY year(date_submitted) )
SELECT a.total_responses, a.complaint_year , b.timely_responses , ROUND(((timely_responses/total_responses)*100),2) as timely_resp_rate  FROM a INNER JOIN b USING(complaint_year) ORDER BY complaint_year;

-- DESCRIBE consumer_complaints; 
   SELECT  * FROM consumer_complaints;
   
-- Category 6: Geographical & Submission Channel Analysis 

-- 30. Which states have the highest percentage of untimely responses?	State-wise untimely response rate
WITH a as (select state , count(*) as total_responses from consumer_complaints group by state),
b as (SELECT state , COUNT(timely_response)  as late_resp  from consumer_complaints WHERE  timely_response = "No"  GROUP BY state)
SELECT state , round(coalesce((late_resp*100)/total_responses),2) as untimely_resp_percentage from a inner join b using(state);

-- 31	Which submission channel receives the most complaints?	Channel-wise complaint count
SELECT submitted_via , count(*) as total_complaints FROM consumer_complaints GROUP BY submitted_via order by total_complaints limit 1 ;







