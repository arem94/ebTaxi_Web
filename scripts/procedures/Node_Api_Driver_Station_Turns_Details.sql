Create proc [dbo].[Node_Api_Driver_Station_Turns_Details]
@driverCode int
,@smartCode int
,@carCode int
,@stCode int
,@companyCode int
AS
BEGIN

		select 
		 TaxiCode as driverCode
		,dbo.Node_UniqDriverCodeToDriverCode(taxicode) as drv3Code
		,concat(p3,' ',Ph,' ',p2) as plaque
		,p3,ph,p2,pIran
		,Color as carColor
		,Tname as carType
		,StRegisterTemp.carcode as carCode
		,StRegisterTemp.smartCode as smartCode
		,dbo.Node_FindDriverType(TaxiCode,smartCode)  as driverType
		,row_number() over (order by  StrIndate, StrInTime asc,strid asc) as turn
		,StrInTime as registerTime
		,StRegisterTemp.StationCode as  stCode
		,dbo.[Node_TurnReasonStr](reasonTurn,opChangeTurn) as reasonTurnStr
		, reasonTurn
		,Name +' '+Family as  driverName
		from StRegisterTemp 
		left outer join Khodro on (Khodro.id=StRegisterTemp.carcode)
		left outer join CarType on (CarType.TCode=Khodro.CType)
		left outer join Drivers on (ParNo=smartCode)
		
		where
		--(isnull(@companyCode,0) = 0 or Khodro.companyCode=@companyCode)
		--and StRegisterTemp.companyCode is not null
		--	and (isnull(@lineCode,0) = 0 or lineCode = @lineCode )and 
		(isnull(@stCode,0) = 0 or StationCode = @stCode )
		--and (CarClass = @classCode)
		and stroutdate is null
		order by regTime asc,strid asc


end