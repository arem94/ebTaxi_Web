Create proc [dbo].[Node_Api_Driver_Current_Trip]
@driverCode int = 0
AS
BEGIN

	declare @fourMinAgo dateTime2(7)
	declare @fromTime char(8)
	declare @fromDate char(10)
	--declare @stCode int = null

	
	set @fourMinAgo = DATEADD(MINUTE,-6,getDate())
	set @fromTime = dbo.Node_2Time(@fourMinAgo)
--	set @fromDate = dbo.Node_2ShamsiDate(@fourMinAgo)
	select * from (
		select top 30
		taxiCode as driverCode ,
		stCode,
		MoshAddr as  [address] ,
		dbo.Node_2Time(publishTime) as saveTime,
		contId as tripCode,
		isnull(gender,-1) as gender,
		case when status = 6 then -1
				 when isnull(taxiCode,0) = 0 then 0
				 when isnull(Presence,0) = 1 then 1
				 when isnull(userChId,0) > 0  then 2 
				 when isnull(FreeService,0) = 1 then 3
				 else 4 end as [status]
		from  ContactsTemp
		left outer join Moshtarek on moshId= moshCode 
		--where isnull(isStCorrect,0) = 0
	--	where stCode = @stCode or isnull(@driverCode ,0)= 0
		where status <> 2
		and Presence <> 1 
		order by contDate desc,contTime desc
	) as a
	where stCode <> 100
	--and (saveTime >= @fromTime)

 end