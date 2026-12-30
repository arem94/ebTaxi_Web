Create procedure [dbo].[Node_Api_Customer_Trip_Status_V2] (@uuid UniqueIdentifier)
as
begin

	--چک میشود اگر سفر فعال و راننده ای اختصاص داده شده باشد موقعیت راننده نیز برای مشترک ارسال میشود
	declare @taxiCode int = 0
	declare @tripCode int = 0

	declare @lat float = 0
	declare @lng float = 0
	declare @bearing float = 0

	Select @taxiCode = taxiCode,
	@tripCode = contId
	from Contacts 
	where
	-- dbo.GetTripStatus(contid)=1  
	--and 
	uuid = @uuid

	select @lat= lat,@lng =lon,@bearing = bearing from Lastlatlon where taxicod = @taxiCode 


	if(@taxiCode>0)
	begin
		select  dbo.GetTripStatus(@tripCode) as tripStatus,@lat as lat,@lng as lng,@bearing as bearing
	end
	else
	begin
		select dbo.GetTripStatus(@tripCode) as tripStatus
	end


end
