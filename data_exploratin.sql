select * 
from Portfolio_Project.dbo.covid_death
order by 3,4

-- Selecting the data that we are going to be using.

select location,date,total_cases,new_cases,total_deaths,population 
from Portfolio_Project.dbo.covid_death
order by 1,2

-- We will be looking at total_cases vs total_deaths.
-- Calculating the likelihood of dying if you contracted Covid in Qatar.
select location,date,total_cases,total_deaths, (cast(total_deaths as float) / cast(total_cases as float)) * 100 as Death_Percentage
from Portfolio_Project.dbo.covid_death
where location like '%Qatar%'
and continent is not null
order by 1,2

-- Looking at total_cases vs population in Qatar.
-- Determining the percentage of the Qatari population that had contracted Covid-19.
select location,date,total_cases,population, (cast(total_cases as float) /cast(population as float)) * 100 as Contraction_Percentage
from Portfolio_Project.dbo.covid_death
where location like '%Qatar%'
order by 1,2

-- Identifying the countries with the highest infection rates compared to their population.
select location, max(total_cases) as highest_infection_count,population, max((cast(total_cases as float) / cast(population as float))) * 100 as Percentage_of_Infected_Population
from Portfolio_Project.dbo.covid_death
where continent is not null
group by location,population
order by Percentage_of_Infected_Population desc

-- Showing the countries with the highest death count per population
select location, max (cast(total_deaths as int)) as total_death_count
from Portfolio_Project.dbo.covid_death
where continent is not null
group by location
order by  total_death_count desc

-- Grouping total deaths by continent.
select location, max(cast(total_deaths as int)) as total_death_count
from Portfolio_Project.dbo.covid_death
where continent is null
group by location
order by  total_death_count desc

-- Grouping global death percentages by continent. 
select date, sum(new_cases) as total_cases , sum(new_deaths) as total_deaths, sum(cast(new_deaths as float))/sum(cast(new_cases as float)) *100 as global_death_percentages
from Portfolio_Project.dbo.covid_death
where continent is not null
group by date
order by  1,2

-- Merging the tables in order to determine how many people in the world have been vaccinated.
select * 
from Portfolio_Project.dbo.covid_death deaths
join Portfolio_Project.dbo.covid_vaccines vaccines
  on deaths.location = vaccines.location
  and deaths.date = vaccines.date 


select deaths.continent, deaths.location, deaths.date , deaths.population, C, 
sum(cast (vaccines.new_vaccinations as bigint)) over (partition by deaths.location order by deaths.location, deaths.date rows between unbounded preceding and current row) as rolling_count_of_people_vaccinated
from Portfolio_Project.dbo.covid_death deaths
join Portfolio_Project.dbo.covid_vaccines vaccines
  on deaths.location = vaccines.location
  and deaths.date = vaccines.date 
where deaths.continent is not null
order by 2,3

--Identifying how many people in each country are vaccinated, therefore a temp table or cte must be created here.

-- Creating the Common Table Expression below.
with PopvsVac (continent, location, date, population, new_vaccinations , rolling_count_of_people_vaccinated)
as
(
select deaths.continent, deaths.location, deaths.date , deaths.population, vaccines.new_vaccinations, 
sum(cast (vaccines.new_vaccinations as bigint)) over (partition by deaths.location order by deaths.location, deaths.date rows between unbounded preceding and current row) as rolling_count_of_people_vaccinated
from Portfolio_Project.dbo.covid_death deaths
join Portfolio_Project.dbo.covid_vaccines vaccines
  on deaths.location = vaccines.location
  and deaths.date = vaccines.date 
where deaths.continent is not null
)
select *, (cast(rolling_count_of_people_vaccinated as float)/population)*100 as percentage_of_population_vaccinated
from PopvsVac

--Identifying how many people in each country are vaccinated, therefore a temp table or cte must be created here.

-- Creating the temporary table below.

create table #percent_populated_vaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
rolling_count_of_people_vaccinated numeric
)
insert into #percent_populated_vaccinated
select deaths.continent, deaths.location, deaths.date , deaths.population, vaccines.new_vaccinations, 
sum(cast (vaccines.new_vaccinations as bigint)) over (partition by deaths.location order by deaths.location, deaths.date rows between unbounded preceding and current row) as rolling_count_of_people_vaccinated
from Portfolio_Project.dbo.covid_death deaths
join Portfolio_Project.dbo.covid_vaccines vaccines
  on deaths.location = vaccines.location
  and deaths.date = vaccines.date 
where deaths.continent is not null

select *, (cast(rolling_count_of_people_vaccinated as float)/population)*100 as percentage_of_population_vaccinated
from #percent_populated_vaccinated

--Creating a view in order to store data that can be visualized on Tableau.
drop view if exists  percent_populated_vaccinated 
go
create view percent_populated_vaccinated as
select deaths.continent, deaths.location, deaths.date , deaths.population, vaccines.new_vaccinations, 
sum(cast (vaccines.new_vaccinations as bigint)) over (partition by deaths.location order by deaths.location, deaths.date rows between unbounded preceding and current row) as rolling_count_of_people_vaccinated
from Portfolio_Project.dbo.covid_death deaths
join Portfolio_Project.dbo.covid_vaccines vaccines
  on deaths.location = vaccines.location
  and deaths.date = vaccines.date 
where deaths.continent is not null

--
select * 
from percent_populated_vaccinated