Create FUNCTION [dbo].[Node_FindAllDriverInAround] ( @lat float, @lng float,@distance int,@eshCode int,@carType int=null,@ignore varchar(2000)='',@companyCode int = 0,@gender int = -1,@tripCode int = null)  
RETURNS varchar(max)
AS  
BEGIN 
	declare @taxiCode varchar(max)
	select  @taxiCode = STRING_AGG(taxiCod,',' )  from (
		select top 100 taxiCod from (
			select distinct taxiCod, dbo.distancefast(lat,lon,@lat,@lng) as distance
			from tblActiveDriver
			left outer join lastlatlon on driverCode = Lastlatlon.taxicod 
			left outer join CarKhat on Lastlatlon.taxicod = CarKhat.Khat2
			left outer join Khodro on Khodro.Id = CarKhat.CarId
			left outer join khat on khat.KhCode = CarKhat.KhatId
			WHERE
			(isnull(@companyCode,0) = 0 or @companyCode = khat.companyCode) and
			DateDiff(MINUTE,dbo.[Node_2DateTime](r_date,r_time),getDate()) < 5
			and dbo.distancefast (lat,lon,@lat,@lng)<@distance
			--فیلتر کردن تاکسی برای مشترک
			and TaxiCod not in (select CarCode from EshLockCar 
									  where EshCode = @eshCode)
			-- حذف رانندگان بر اساس ورودی
			and TaxiCod not in (select [value] from string_split(@ignore,','))
			and TaxiCod not in (select 
									taxicode
									from ContactsTemp 
									where
									[status]=1 
									and isnull(Finished ,0) = 0
									and ContDate = dbo.FN_MiladiToShamsi(GETDATE()) 
									--and SendTime>DATEADD(SECOND,-240,getDate())
				
			)	
			and (isnull(@gender,-1)=-1 or dbo.[Node_FindGenderBySmartCode](tblActiveDriver.smartCode)=@gender)
			and isnull(tblActiveDriver.isActive,0) = 1
			and isnull(Khodro.CarClass,0) >= @carType 
			--and dbo.Node_DriverHaveTripAccessibility(@tripCode,taxiCod) = 1

			) as a 
		 order by distance asc
	) as c


	Return @taxiCode

END



