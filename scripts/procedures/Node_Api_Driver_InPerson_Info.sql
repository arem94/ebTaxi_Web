Create proc [dbo].[Node_Api_Driver_InPerson_Info]
@tel varchar(11),
@driverCode BigInt,
@companyCode int = 1
AS
BEGIN
	
  set @tel = dbo.RemoveFirstZero(@tel)
  declare @lockCount int  ----مشتری قفل اسا
  declare @moshCode int   ---- کد مشتری
  declare @moshid int      
  declare @moshtel varchar(10)  --- تلقن
  declare @moshName varchar(50)  --- تلقن
  
  declare @stCode int
  declare @stName varchar(100)
  	declare @lat float = 0 
	declare @lng float = 0
	select @lat = lat , @lng = lon from Lastlatlon where taxicod = @driverCode
	set @stCode = dbo.Node_FindSt(@lat,@lng,1,@companyCode)   
	select @stName = StName from Stations where StId = @stCode
	select top 1 @moshCode=Eshid from Eshterakat left outer join  EshTels on(Eshcode=EshId) where ((EshTel=@tel)or(MainMob=@tel))

	select top 1 @moshCode=EshCode from EshTels where  EshTel=@tel

	select top 1 @moshid=MoshId,@moshName=moshName from Moshtarek where  IsArc=0 and MoshTel=@tel     order by MoshId desc 
   
	if (@moshid=0) and (len(@tel)=10)
	begin
		select top 1 @moshName=moshName from Moshtarek where  IsArc=0 and Moshzone=@tel       order by MoshId desc    
	end

	select  
	1 as [status],
	'' as msg,
	isnull(@moshName,'') custName,  
	@stName as stName,
	@stCode as stCode
END

