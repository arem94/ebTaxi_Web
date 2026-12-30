Create proc [dbo].[Node_Api_Driver_FreePassenger]
@companyCode int = 0
AS
BEGIN
  select    -- ليست تمام موقيعتي مسافرين ازاد
	isnull(cast(Lat as numeric(18,5)),0) as lat,
	isnull(cast(Long as numeric(18,5)),0) as lng,
	isnull(servicetype,0) as serviceType 
	from passengersTemp
	where isnull(companyCode,0)=0 or  companyCode = @companyCode

 end     
