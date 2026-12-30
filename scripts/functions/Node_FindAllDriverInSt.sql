Create FUNCTION [dbo].[Node_FindAllDriverInSt] (@stCode int,@eshCode int,@carType int=null,@ignore varchar(2000)='',@gender int = -1,@tripCode int=0)  
RETURNS varchar(max)
AS  
BEGIN 
	declare @taxiCode varchar(max)
	declare @t1 varchar(10)
	declare @t2 varchar(10)

	select @taxiCode = STRING_AGG(taxiCode,',' ) WITHIN GROUP (ORDER BY regTime )  from (
		SELECT DISTINCT  taxiCode
		 ,MAX(StrIndate) as stInDate 
		 ,MAX(StrInTime)  as strInTime
		 ,max(regTime) as regTime
		FROM StRegisterTemp 
		left outer join CarKhat on StRegisterTemp.TaxiCode = CarKhat.Khat2
		left outer join Khodro on Khodro.Id = CarKhat.CarId
		where  StationCode = @stCode
		and StrOutDate is null
		--فیلتر کردن تاکسی برای مشترک
		and TaxiCode not in (select CarCode from EshLockCar 
							  where EshCode = @eshCode)
		-- حذف رانندگان بر اساس ورودی
		and TaxiCode not in (select [value] from string_split(@ignore,','))
		--فیلتر براساس جنسیت
		and (isnull(@gender,-1)=-1 or dbo.[Node_FindGenderBySmartCode](smartCode)=@gender)
		and Khodro.CarClass >= isnull(@carType ,0)
	    and dbo.checkIsValidTraffical(dbo.Node_DriverCode2CarCode(taxiCode),@tripCode)=1
		and dbo.Node_DriverHaveTripAccessibility(@tripCode,taxiCode) = 1

		GROUP BY taxiCode 
	) as a

	Return @taxiCode

END

