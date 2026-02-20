select * from IPLPlayers

--Q1. total spends on players for each team

select Team, SUM(Price_in_cr) [Total Spends] from IPLPlayers
group by Team
order by [Total Spends]


--Q2 Top 3 highest paid all rounders across all teams

select Top 3 * from IPLPlayers
where Role = 'All-rounder'
order by Price_in_cr desc

--Q3 find the highest priced player from each team

with CTE as (
select *,dense_rank() over(partition by team order by price_in_cr desc) as [Row_no]
from IPLPlayers
)

select Player,Price_in_cr,Team from CTE
where [Row_no] = 1 

--Q4 Rank players in each team by their price and list top 2 from each team

with CTE as(
	select *,row_number() over(partition by team order by price_in_cr desc) as [Rank]
	from IPLPlayers
)

select * from CTE where Rank <= 2

--Q5 find most expensive player from each team and the 2nd most expensive player name and price


with CTE as(
	select team,player,Price_in_cr,row_number() over(partition by team order by price_in_cr desc) as [Rank]
	from IPLPlayers
)

select * from (select *,lead(Price_in_cr) over(partition by team order by price_in_cr desc) [2nd expensive price],
lead(player) over(partition by team order by price_in_cr desc) [2nd expensive player]
from CTE where Rank <= 2) i where Rank = 1

--Q6 % contribution of each player's price to their teams total spending
	

select i.Player,i.Team,
cast(cast(round((i.Price_in_cr/j.[total price])*100,1) as decimal(5,1)) as varchar(10)) + '%'
[% contribution] 
from (select player,team,
Price_in_cr from IPLPlayers) i left join (select Team,SUM(Price_in_cr) [total price] from IPLPlayers
group by Team) j on i.team = j.team

--2nd way

select Player, Team, price_in_cr, cast(price_in_cr/ (SUM(price_in_cr) over(partition by team))*100 as
decimal(5,1))
as contributionpercentage
from IPLPlayers


--Q7 classify players as High, medium & low based on below rules
-- High Price > 15 cr
-- Medium price >5 cr
-- Low price <5 cr


with CTE as (
select *,
case
	when Price_in_cr > 15 then 'High'
	when Price_in_cr between 5 and 15 then 'Medium'
	else 'Low'
end as [Player_category]
from IPLPlayers
)

select Player_category,count(*) [No. of Players] from CTE
group by Player_category


--Q8 find Avg price of Indian players and compare with overseas players using subquery

select Type,Avg(Price_in_cr) from IPLPlayers
group by Type

select 'Indian' as PlayerType, (select AVG(price_in_cr) from IPLPlayers
where Type like 'India%') as Avg_Price
Union All
select 'Overseas' as Playertype, (select AVG(price_in_cr) from IPLPlayers
where Type like 'Overseas%') as Avg_price


--Q9  identify players who earn more than the avg price of their team


with CTE as(
select Player, Team, price_in_cr, Avg(price_in_cr) over(partition by team) [Avg_price] 
from IPLPlayers
)

select * from CTE
where price_in_cr > Avg_price

--Q10 For each role, find most expensive player and their price using a correlated subquery

select * from IPLPlayers

select * from (select *,DENSE_RANK() over(partition by Role order by price_in_cr desc) [Rank] 
from IPLPlayers) i
where Rank = 1

--2nd way

select Player, Role, Price_in_cr from
IPLPlayers i where Price_in_cr = 
(select MAX(price_in_cr) from IPLPlayers
where Role = i.role)



