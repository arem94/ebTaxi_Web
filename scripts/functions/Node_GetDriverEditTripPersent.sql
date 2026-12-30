Create FUNCTION [dbo].[Node_GetDriverEditTripPersent]  (@driverCode int,@beforeDay int)
RETURNS int  AS  
BEGIN 
	declare @persent int
	declare @10dayAgo char(10) = dbo.Node_2Shamsidate(DATEADD(DAY,-@beforeDay,getDate()))
	select @persent = persent
	from (select taxiCode,sum(case when reqid is not null then 1 else 0 end)*100.0 /count(*) as persent ,count(*) count,sum(case when reqid is not null then 1 else 0 end) editSum from Contacts 
	left outer join tblSupportRequest on contid  = tripCode and driverCode is not null
	where contdate >= @10dayAgo

	and taxiCode = @driverCode
	-- and (sum(case when reqid is not null then 1 else 0 end)*100.0 /count(*)) > 30
	group by taxiCode ) a 
	order by editSum desc

	return @persent
end