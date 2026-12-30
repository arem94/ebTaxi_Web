select top 10 taxiCode,sum(cnt) as cnt from
(
select taxiCode,count(*) as cnt from  Shekayat
where shekCode = 3
and shekDate > '1405/08/01'
group by taxiCode 

union all

select taxiCode,count(*) as cnt from tblCallResult 
left outer join Contacts on tripCode = contid 
where opResult = 4 and startTime > 1792701000
group by taxiCode 
) a
where taxiCode is not null
group by taxiCode 
order by sum(cnt) desc