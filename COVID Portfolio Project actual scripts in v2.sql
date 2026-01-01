select*
from PortflioProject..CovidDeaths
where continent is not null
order by 3,4

--select*
--from PortflioProject..Covidvaccination
--order by 3,4

select location, date, total_cases, new_cases, total_deaths, population
from PortflioProject..CovidDeaths
where continent is not null
order by 1,2

select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
from PortflioProject..CovidDeaths
where location like '%states%'
and continent is not null
order by 1,2

select location, date, total_cases, population, (total_cases/population)*100 as Percentageofpopulation
from PortflioProject..CovidDeaths
where continent is not null
--where location like '%states%'
order by 1,2

select location, max(total_cases) as HighestInfectionCount, population, max((total_cases/population))*100 as Percentageofpopulation
from PortflioProject..CovidDeaths
where continent is not null
--where location like '%states%'
group by population,location
order by Percentageofpopulation desc


select continent, max(cast(total_deaths as int)) as totalDeathCount
from PortflioProject..CovidDeaths
where continent is not null
--where location like '%states%'
group by continent
order by totalDeathCount desc

--global numbers

select  sum(new_cases) as total_cases, sum(cast(new_deaths as int)) as total_deaths, sum(cast(new_deaths as int))/sum(new_cases)*100 as DeathPercentage
from PortflioProject..CovidDeaths
where continent is not null
--where location like '%states%'
--group by date
order by 1,2

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(cast(vac.new_vaccinations as int)) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated

from PortflioProject..CovidDeaths dea
join PortflioProject..Covidvaccination vac
 on dea.location = vac.location
 and dea.date = vac.date
 where dea.continent is not null
 order by 2,3
 

 --cte

 with PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
 as 
 (
 select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(CONVERT(int,vac.new_vaccinations )) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from PortflioProject..CovidDeaths dea
join PortflioProject..Covidvaccination vac
 on dea.location = vac.location
 and dea.date = vac.date
 where dea.continent is not null
 --order by 2,3
 )
 select*, (RollingPeopleVaccinated/Population)*100
 from PopvsVac

 --temp table
 drop table if exists #PercentagePopulationVaccinated
 create table #PercentagePopulationVaccinated
 (
 Continent nvarchar(255),
 Location nvarchar(255),
 Date datetime,
 Population numeric,
 New_vaccination numeric,
 RollingPeopleVaccinated numeric
 )

 insert into #PercentagePopulationVaccinated
  select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(CONVERT(int,vac.new_vaccinations )) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from PortflioProject..CovidDeaths dea
join PortflioProject..Covidvaccination vac
 on dea.location = vac.location
 and dea.date = vac.date
 --where dea.continent is not null
 --order by 2,3
 
 select*, (RollingPeopleVaccinated/Population)*100
 from #PercentagePopulationVaccinated

 --creating view to store data for later visualizations

 create view PercentagePopulationVaccinated as 
 select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
sum(CONVERT(int,vac.new_vaccinations )) over (Partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
from PortflioProject..CovidDeaths dea
join PortflioProject..Covidvaccination vac
 on dea.location = vac.location
 and dea.date = vac.date
 where dea.continent is not null
 --order by 2,3


 select* 
 from PercentagePopulationVaccinated
