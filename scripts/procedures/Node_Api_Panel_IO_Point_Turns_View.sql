Create  proc [dbo].[Node_Api_Panel_IO_Point_Turns_View]
 @companyCode int
,@lineCode int
,@classCode int
,@userCode int
,@stCode int
,@pageNumber int = 0
,@driverCode int = 0
,@driverName Varchar(100) = null
,@carType Varchar(100) = null
AS
BEGIN
	declare @pageSize int = 1000
	select * from (
		select 
		 TaxiCode as driverCode
		,dbo.Node_UniqDriverCodeToDriverCode(taxicode) as drv3Code
		,concat(p3,' ',Ph,' ',p2) as plaque
		,p3,ph,p2,isnull(pIran,12) as pIran
		,Color as carColor
		,Tname as carType
		,StRegisterTemp.carcode as carCode
		,StRegisterTemp.smartCode as smartCode
		,dbo.Node_FindDriverType(TaxiCode,smartCode)  as driverType
		,row_number() over (order by StRegisterTemp.regTime) as turn
		,StRegisterTemp.regTime as registerTime
		
		,concat(Name ,' ',Family) as  driverName
		,[dbo].[Node_isDriverShift](taxiCode,smartCode,getDate()) as isShift
		,[dbo].[Node_GetDriverShiftName](taxiCode,smartCode) as shiftName
		,[dbo].[Node_GetDriverGroupName](taxiCode,smartCode) as groupName
		from StRegisterTemp 
		left outer join Khodro on (Khodro.id=StRegisterTemp.carcode)
		left outer join CarType on (CarType.TCode=Khodro.CType)
		left outer join Drivers on (ParNo=smartCode)
		
		where
		(isnull(@companyCode,0) = 0 or Khodro.companyCode=@companyCode)
		and StRegisterTemp.companyCode is not null
	--	and (isnull(@lineCode,0) = 0 or lineCode = @lineCode )
		and (isnull(@stCode,0) = 0 or StationCode = @stCode )
		and (CarClass = @classCode)
		and stroutdate is null 
		group by  TaxiCode 
		,p3,ph,p2,pIran
		,Color 
		,Tname 
		,StRegisterTemp.carcode 
		,StRegisterTemp.smartCode 
		,StrInDate, StrInTime
		,Name ,Family ,
		regTime
	) a
	where 
	(isnull(@driverCode,0) = 0 or @driverCode = driverCode or @driverCode = drv3Code)
	and (isnull(@driverName,'') ='' or driverName like '%'+@driverName+'%' )
	and (isnull(@carType,'') = '' or carType like '%'+@carType+'%')

	order by registerTime asc OFFSET isnull(@pageNumber*@pageSize,0) ROWS FETCH NEXT @pageSize ROWS ONLY

end
