Create proc [dbo].[GetStInfoDriver]
@usercode int
,@imei  varchar(20)
AS
BEGIN
    select 
	StId,StName,dbo.GetStMoshSerCountDriver(StId) as scount,dbo.GetStRegListDriver(StId) as StList,dbo.GetStRegCountDriver(StId) as tedad
	from  Stations  
	where isnull(displayForDriver,1)=1
 end     
