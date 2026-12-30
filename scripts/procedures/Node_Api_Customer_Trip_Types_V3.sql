Create proc [dbo].[Node_Api_Customer_Trip_Types_V3]
	@addresses AddressModelV2 READONLY ,
	@userCode int,
	@phoneNumber varchar(11),
	@category int,
	@tripType int = -1 --optional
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
        declare @distance int = 0
  
        select @oLat=lat, @oLng=lng
        from @addresses
        where [rowid]=1
  
        select @rcount=count([rowid])
        from @addresses
        if @rcount>=2
        begin
		select @d1Lat=lat, @d1Lng=lng , @distance = distance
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
        and category = @category
        and (ISNULL(@tripType,-1)=-1 or @tripType = classId )
        and ((classId in (select distinct classCode
												from CarClassTaximeter
												where  startStation<=@stcode and endStation>=@stcode ) 
								  )
	    )
        and @distance > 0
END
  

