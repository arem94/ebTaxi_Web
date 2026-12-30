CREATE  FUNCTION [dbo].[GetNearTaxiWithClass]( @lat1 float , @long1 float,@nSt smallint,@carclass int,@SexType int)
RETURNS int
begin 
  declare @tcode int
  declare @isoutSide int


  select @isoutSide=isnull(outsideCity,0) from Stations where stid=@nSt

  if isnull(@isoutSide,0)=0
  begin
	  select top 1 @tcode=TaxiCode from StRegisterTemp where StrOutDate is null  and StationCode=@nSt
	  and StrIndate+StrInTime<=dbo.FN_MiladiToShamsi(GETDATE())+convert(char(8),CONVERT(time,GETDATE()))  and Dbo.IsOnLineDriver(TaxiCode)=1  
	  and ( (@carclass=0)or(Dbo.GetCarClass(TaxiCode)=@carclass) ) 
	  and ((@SexType=0) or (dbo.GetDriverSex(TaxiCode)=@SexType) )
	  and (dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),StationCode)=1)
	  order by StrIndate,StrInTime
  end
  else
  begin
	  select top 1 @tcode=TaxiCode from StRegisterOutCity where StrOutDate is null  and StationCode=@nSt
	  and StrIndate+StrInTime<=dbo.FN_MiladiToShamsi(GETDATE())+convert(char(8),CONVERT(time,GETDATE()))  and Dbo.IsOnLineDriver(TaxiCode)=1  
	  and ( (@carclass=0)or(Dbo.GetCarClass(TaxiCode)=@carclass) ) 
	  and ((@SexType=0) or (dbo.GetDriverSex(TaxiCode)=@SexType) )
	  and (dbo.checkIsValidTrafficalStation(dbo.GetLastKhodId(TaxiCode),StationCode)=1)
	  order by StrIndate,StrInTime
  end
  return isnull(@tcode,0)
end
