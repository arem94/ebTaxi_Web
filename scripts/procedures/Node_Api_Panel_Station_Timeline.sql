Create proc [dbo].[Node_Api_Panel_Station_Timeline]
@userCode int,
@stCode int,
@checkTime datetime2(7)
as
begin
	select * from  StRegister 
	where 
	StationCode = @stCode
	and strInDate = dbo.Node_2ShamsiDate(@checkTime) 
	and (strOutTime > dbo.Node_2Time(@checkTime) or strOutTime is null)
	and StrInTime < dbo.Node_2Time(@checkTime) 
	order by StrInTime	
end

