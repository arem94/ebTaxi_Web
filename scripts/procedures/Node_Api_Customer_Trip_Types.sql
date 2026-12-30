Create proc [dbo].[Node_Api_Customer_Trip_Types]
	@addresses AddressModel READONLY ,
	@userCode int,
	@phoneNumber varchar(11)
AS
BEGIN
	declare @rcount int
	declare @oLat numeric(18,6)
	declare @oLng numeric(18,6)
	declare @d1Lat numeric(18,6)
	declare @d1Lng numeric(18,6)
	declare @d2Lat numeric(18,6)
	declare @d2Lng numeric(18,6)
	declare @stcode int

	declare @prow int
	select @prow=count(classCode)
	from CarClassCalcPrices


	select @oLat=lat, @oLng=lng
	from @addresses
	where [rowid]=1

	select @rcount=count([rowid])
	from @addresses
	if @rcount>=2
	begin
		select @d1Lat=lat, @d1Lng=lng
		from @addresses
		where [rowid]=2
	end

	if @rcount>=3
	begin
		select @d2Lat=lat, @d2Lng=lng
		from @addresses
		where [rowid]=3
	end
	set @stcode=dbo.Node_FindSt(@oLat,@oLng,1,1)  

	select classId as tripTypeCode,
		className as tripTypeStr,
		classDesc as tripTypeDesc,
		classImage as iconUrl
	from CarClass
	where isActive = 1
		and ( (isnull(@prow,0)=0)
		or ( classId in (    select distinct classCode
		from CarClassTaximeter
		where  startStation<=@stcode and endStation>=@stcode ) 
		 )
	    )
END

