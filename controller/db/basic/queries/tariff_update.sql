DECLARE @OutputTable TABLE (
    Id INT
);

declare @_tariffCode int 
MERGE [dbo].[tblTariff]  as t1
using (values (@tariffCode)) as t2 (tId)
on t1.tid = t2.tId
when MATCHED  then
	update set 
	tariffName  = @tariffName ,
	companyCode  = @companyCode ,
	lineCode  = @lineCode ,
	classCode  = @classCode ,
	degree  = @degree ,
	fromSt  = @fromSt ,
	toSt  = @toSt ,
	pricePerKM  = @pricePerKM ,
	incomePrice  = @incomePrice ,
	pricePerStoppingMin  = @pricePerStoppingMin ,
	pricePerTrafficMin = @pricePerTrafficMin,
	pricePerMovingMin  = @pricePerMovingMin ,
	maxStopSpeed  = @maxStopSpeed ,
	specialPercent  = @specialPercent ,
	useInTaximeter  = @useInTaximeter ,
	useInCustomer  = @useInCustomer ,
	useInOperator  = @useInOperator ,
	roundNumber  = @roundNumber ,
	startTime = @startTime,
	endTime = @endTime,
	stepCount = @stepCount,
	stepPrice = @stepPrice ,
	tariffDesc = @tariffDesc ,
	tariffIconUrl = @tariffIconUrl,
	isDefault = @isDefault
WHEN NOT MATCHED then
	insert (addedBy ,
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
	saveTime,
	stepCount,
	stepPrice,
	tariffDesc,
	tariffIconUrl,
	isDefault)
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
	getDate(),
	@stepCount,
	@stepPrice,
	@tariffDesc,
	@tariffIconUrl,
	@isDefault)

OUTPUT INSERTED.tId
INTO @OutputTable (Id);

SELECT @_tariffCode = Id
FROM @OutputTable;


delete from tblTariffRules where tId = @_tariffCode

insert into tblTariffRules (tId,conditionCode,fromValue,toValue,priceType,price,userCode,orderNumber)
select @_tariffCode,
conditionCode,
[fromValue],
[toValue],
[priceType] ,
[price],
@userCode,
orderNumber
from openjson(@rules)WITH (
	conditionCode INT,
	[fromValue] INT,
	[toValue] INT,
	priceType INT,
	price INT,
	orderNumber int
)
select @_tariffCode as tariffCode
