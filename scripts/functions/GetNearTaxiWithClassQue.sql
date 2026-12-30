
create  FUNCTION [dbo].[GetNearTaxiWithClassQue]( @lat1 float , @long1 float,@nSt smallint,@carclass int,@SexType int,@que int)
RETURNS int
begin 
  declare @tcode int
  select top 1 @tcode=TaxiCode from StRegisterTemp where StrOutDate is null  and StationCode=@nSt
  and StrIndate+StrInTime<=dbo.FN_MiladiToShamsi(GETDATE())+convert(char(8),CONVERT(time,GETDATE()))  and Dbo.IsOnLineDriver(TaxiCode)=1  
  and ( (@carclass=0)or(Dbo.GetCarClass(TaxiCode)=@carclass) ) 
 -- and ((@SexType=0 and dbo.MansServiceOk(TaxiCode)=1)or
  and ((@SexType=0) or (dbo.GetDriverSex(TaxiCode)=@SexType) )

  and ((@que=0) or (dbo.GetCarQue(TaxiCode)=@que) )

  order by StrIndate,StrInTime
  return isnull(@tcode,0)
end