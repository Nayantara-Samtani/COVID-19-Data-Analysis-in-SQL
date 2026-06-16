SELECT *
FROM ProjectPortfolio..CovidDeaths
ORDER BY 3,4

SELECT *
FROM ProjectPortfolio..CovidVaccinations
ORDER BY 3,4

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM ProjectPortfolio..CovidDeaths
ORDER BY 1, 2

--death to cases--
SELECT Location, date, total_cases,total_deaths, (total_deaths/total_cases) * 100 AS DeathPercentage
FROM ProjectPortfolio..CovidDeaths
WHERE location like '%states%'
ORDER BY 1, 2

--death to population--
SELECT Location, date, total_cases,population, (total_cases/population) * 100 AS Case_to_population
FROM ProjectPortfolio..CovidDeaths
WHERE location like '%states%'
ORDER BY 1, 2

--Country with highest number of cases to population
SELECT Location, population, MAX(total_cases) AS max_cases , MAX((total_cases/population)) *100 AS max_cases_per_country
FROM ProjectPortfolio..CovidDeaths
GROUP BY location, population
ORDER BY max_cases_per_country DESC

--Countries with highest death count per population
SELECT location, MAX (CAST(total_deaths AS INT)) AS total_death_count
FROM ProjectPortfolio..CovidDeaths
WHERE continent is NOT NULL
GROUP BY Location
ORDER BY total_death_count DESC

--continents with highest death count per continent
SELECT location, MAX (CAST(total_deaths AS INT)) AS total_death_count
FROM ProjectPortfolio..CovidDeaths
WHERE continent is NULL
GROUP BY location
ORDER BY total_death_count DESC

--OR?--
SELECT continent, MAX (CAST(total_deaths AS INT)) AS total_death_count
FROM ProjectPortfolio..CovidDeaths
WHERE continent is not NULL
GROUP BY continent
ORDER BY total_death_count DESC

--global deaths--

SELECT SUM(new_cases) as total_cases, SUM(CAST(new_deaths AS INT)) AS total_deaths, SUM(CAST (New_deaths AS INT))/SUM (New_cases) * 100 as Death_Percentage
FROM ProjectPortfolio..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 1, 2

WITH PopsVac (Continent, Location, Date, Population, New_vaccinations, RollingPeopleVaccinated)
AS
(
SELECT dea. continent, dea. location, dea.date, dea. population, vac.new_vaccinations,
SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.Date) AS RollingPeopleVaccinated
FROM ProjectPortfolio..CovidDeaths dea
JOIN ProjectPortfolio..CovidVaccinations vac
	ON dea.location = vac.location
	AND dea. date = vac. date
WHERE dea. continent IS NOT NULL
--ORDER BY 2, 3 
)
SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PopsVac