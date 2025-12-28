----- Reordering data in desc order based on location and date
select *
from PortfolioProject..CovidDeaths
where continent is not null -- to ensure continents are not captured as countries
order by 3,4;

select *
from PortfolioProject..CovidVaccinations
where continent is not null
order by 3,4;


----- Select data we are going to use
select location, date, total_cases, new_cases, total_deaths, population
from PortfolioProject..CovidDeaths
where continent is not null
order by location, date;


-- Looking at total_cases vs total_deaths
-- Likelihood of dying in SG if you had contracted covid in 2020-2021
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as Death_Percentage
from PortfolioProject..CovidDeaths
where location like 'singapore' and continent is not null
order by location, date;


-- Looking at total_cases vs population
-- Likelihood of contracting covid in SG in 2020-2021
select location, date, total_cases, population, (total_cases/population)*100 as Covid_Percentage
from PortfolioProject..CovidDeaths
where location like 'singapore' and continent is not null
order by location, date;


-- Showing which countries have the highest infection rate compared to population
select location, population, max(total_cases) as HighestInfectionCount, max((total_cases/population))*100 
as PercentPopulationInfected
from PortfolioProject..CovidDeaths
where continent is not null
group by location, population -- aggregates (combines) rows that have the same values in specified columns
order by PercentPopulationInfected desc; -- sorts in DESC order


-- Showing countries with the highest death count per population
select location, max(cast(Total_deaths as int)) as TotalDeathCount -- cast because of issues with varchar dt of Total_deaths
from PortfolioProject..CovidDeaths
where continent is not null
group by location
order by TotalDeathCount desc;


-- Showing continents with the highest death count per population
select location, max(cast(Total_deaths as int)) as TotalDeathCount -- cast because of issues with varchar dt of Total_deaths
from PortfolioProject..CovidDeaths
where continent is null
group by location
order by TotalDeathCount desc;

-- Global numbers
-- By date
select date, sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100
as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
group by date
order by date, total_cases;

-- Overall
select sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100
as DeathPercentage
from PortfolioProject..CovidDeaths
where continent is not null
order by total_cases;



----- Looking at Total population vs Vaccinations; CTE
with PopvsVac(continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location 
order by dea.location, dea.date) as RollingPeopleVaccinated -- cumulative vax count ordered by loc & date

from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccinations vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null
-- order by 2,3 -- location, date
)
select *, (RollingPeopleVaccinated/population)*100
from PopvsVac;


----- Temp Table
DROP TABLE IF EXISTS #PercentPopulationVacc; -- IMPT!
create table #PercentPopulationVacc
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
);

insert into #PercentPopulationVacc

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location 
order by dea.location, dea.date) as RollingPeopleVaccinated -- cumulative vax count ordered by loc & date

from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccinations vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null;
-- order by 2,3 -- location, date

select *, (RollingPeopleVaccinated/population)*100
from #PercentPopulationVacc
order by continent, location, date;


----- Creating View to store our data for visualisation
create view PercentPopulationVacc as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(cast(vac.new_vaccinations as int)) over (partition by dea.location 
order by dea.location, dea.date) as RollingPeopleVaccinated -- cumulative vax count ordered by loc & date

from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccinations vac
	on dea.location = vac.location 
	and dea.date = vac.date
where dea.continent is not null;
-- order by 2,3 -- location, date