Create proc [dbo].[Node_Api_Panel_Setting_Tariff_Add_V2]
@userCode int,
@tariffName Varchar(100),
@companyCode int,
@lineCode int,
@classCode int,
@degree int,
@fromSt int,
@toSt int,
@pricePerKM int,
@incomePrice int,
@pricePerStoppingMin int,
@pricePerTrafficMin int,
@pricePerMovingMin int,
@maxStopSpeed int,
@specialPercent int,
@useInTaximeter int,
@useInCustomer int,
@useInOperator int,
@roundNumber int,
@startTime datetime2(7),
@endTime dateTime2(7),
@rules varchar(max)
as
begin

INSERT INTO [dbo].[tblTariff]
           (addedBy ,
			tariffName ,
			companyCode ,
			lineCode ,
			classCode ,
			degree ,
			fromSt ,
			toSt ,
			pricePerKM ,
			incomePrice ,
			pricePerStoppingMin ,
			pricePerTrafficMin ,
			pricePerMovingMin ,
			maxStopSpeed ,

			specialPercent ,
			useInTaximeter ,
			useInCustomer ,
			useInOperator ,
			roundNumber ,
			startTime,
			endTime,
			saveTime)
     VALUES
           (@userCode ,
			@tariffName ,
			@companyCode ,
			@lineCode ,
			@classCode ,
			@degree ,
			@fromSt ,
			@toSt ,
			@pricePerKM ,
			@incomePrice ,
			@pricePerStoppingMin ,
			@pricePerTrafficMin ,
			@pricePerMovingMin ,
			@maxStopSpeed ,

			@specialPercent ,
			@useInTaximeter ,
			@useInCustomer ,
			@useInOperator ,
			@roundNumber ,
			@startTime ,
			@endTime ,
			getDate())

	declare @tariffCode int 
	set @tariffCode = @@IDENTITY
	SELECT @tariffCode= SCOPE_IDENTITY();


	insert into tblTariffRules (tId,conditionCode,fromValue,toValue,priceType,price,userCode)
	select @tariffCode,
	conditionCode,
	[fromValue],
	[toValue],
	[priceType] ,
	[price],
	@userCode
	from  openjson(@rules)WITH (
        conditionCode INT,
        [fromValue] INT,
        [toValue] INT,
		priceType INT,
        price INT
    )
end