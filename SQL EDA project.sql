-- Data Cleaning


SELECT *
FROM  layoffs_staging;


CREATE TABLE layoffs_staging
LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

SELECT *,
ROW_NUMBER() OVER( PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date', stage,country, funds_raised_millions) 
as row_num FROM layoffs_staging;

WITH duplicate_cte AS(
SELECT *,
ROW_NUMBER() OVER( PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) 
As row_num FROM layoffs_staging)

SELECT* 
FROM duplicate_cte
WHERE row_num > 1;

SELECT *
FROM layoffs_staging
WHERE company = 'casper';



CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;




select * 
from layoffs_staging2;

INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER( PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 'date', stage, country, funds_raised_millions) 
As row_num FROM layoffs_staging;

select* from layoffs_staging2;

select*from layoffs_staging2
where row_num>1;


delete from layoffs_staging2
where row_num>1;

SET SQL_SAFE_UPDATES=0;

select* from layoffs_staging2;



SELECT DISTINCT(trim(COMPANY))
FROM layoffs_staging2;


update layoffs_staging2
set company=trim(company);

select distinct(industry)
from layoffs_staging2;

select * 
from layoffs_staging2
where industry like 'crypto%';

update layoffs_staging2
set industry = 'crypto'
where industry like 'crypto%';

select *
from layoffs_staging2
order by 1;

update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'united states%';


select `date`,
str_to_date(`date`, '%m/%d/%Y')
from layoffs_staging2;


update layoffs_staging2
set`date` = str_to_date(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` date;

select * 
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_staging2
where company = 'airbnb';

select *
from layoffs_staging2 t1
join layoffs_staging2 t2
   on t1.company = t2.company
   where t1.industry is null 
   and t2.industry is not null;
   
   update layoffs_staging2 t1
   join layoffs_staging t2
     on t1.company = t2.company
     set t1.industry= t2.industry
     where t1.industry is null 
   and t2.industry is not null;
   
   update layoffs_staging2
   set industry = null
   where industry = '';
   
   alter table layoffs_staging2  
   drop column row_num;
   
   
   select*
   from layoffs_staging2;
   
   select max(total_laid_off), max(percentage_laid_off)
   from layoffs_staging2;
   
   select *
   from layoffs_staging2
   where percentage_laid_off = 1
   order by funds_raised_millions desc;
   
   
   select company, sum(total_laid_off)
   from layoffs_staging2
   group by company
   order by 2 desc;
   
   select min(`date`), max(`date`)
   from layoffs_staging2;
   
    select industry, sum(total_laid_off)
   from layoffs_staging2
   group by industry
   order by 2 desc;
   
     select country, sum(total_laid_off)
   from layoffs_staging2
   group by country
   order by 2 desc;
   
    select year(`date`), sum(total_laid_off)
   from layoffs_staging2
   group by year(`date`)
   order by 1 desc;
   
select substring(`date`,1,7) as 'month', sum(total_laid_off)
from layoffs_staging2
where substring(`date`,1,7) is not null
group by substring(`date`,1,7)
order by 1 asc;

with rolling_total as
(select substring(`date`,1,7) as `month`, sum(total_laid_off) as total_off
from layoffs_staging2
where substring(`date`,1,7) is not null
group by `month`
order by 1 asc)
select `month`  , total_off,  sum(total_off) over(order by `month` ) as rolling_total
from rolling_total;

select company, sum(total_laid_off)
   from layoffs_staging2
   group by company
   order by 2 desc;
   
   select company, year(`date`),  sum(total_laid_off)
   from layoffs_staging2
   group by company, year(`date`)
   order by 3 desc;
   
   
   
   with company_year (company, years, total_laid_off) as (
    select company, year(`date`),  sum(total_laid_off)
   from layoffs_staging2
   group by company, year(`date`)
   ), company_year_rank as
   (select*,
   dense_rank() over(partition by years order by total_laid_off desc) as ranking
   from company_year
   where years is not null)
   select* 
   from company_year_rank
   where ranking <= 5;


   

     








