Create proc [dbo].[Node_Api_Survey_DriverPosition_View]
@refNum varchar(10)
AS
BEGIN
    declare @id int
	declare @taxiCode int
	declare @tripCode int

	declare @lat float
	declare @lng float
	declare @bearing float
	declare @time varchar(8)
	declare @date varchar(10)
	declare @speed float

	select @tripCode = contid , @taxiCode = isnull(taxiCode,0) from ContactsTemp where encryptId = @refNum
	set @id=0

	 select 
	 @lat=LatFloat,
	 @lng=LonFloat,
	 @date=r_date,
	 @time=r_time,
	 @speed=Speed,
	 @bearing=bearing
	 from Lastlatlon 
	 where taxicod = @taxiCode
	 and (dbo.GetTripStatus(@tripCode)=0 or dbo.GetTripStatus(@tripCode)=1 )
	
	 select 
	 isnull(@lat,0) as lat,
	 isnull(@lng,0) as lng,
	 isnull(@date,'') as date,
	 isnull(@time,'') as time,
	 isnull(@bearing,0) as bearing,
	 isnull(@speed,0) as speed
	  

end

