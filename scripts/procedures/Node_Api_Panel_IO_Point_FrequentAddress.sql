Create proc [dbo].[Node_Api_Panel_IO_Point_FrequentAddress]
 @companyCode int
,@userCode int 
,@stCode int
,@lineCode int

AS
BEGIN

	select 
	id as frequentCode,
	title,
	fullAddress,
	lat,
	lng,
	stCode ,
	dbo.Node_CalcOfflineDistance(@stCode,lat,lng) as distance,
	dbo.Node_CalcOfflineDuration(@stCode,lat,lng) as duration,
	900 as traffic
	from  tblFrequentAddress 
	where isnull(@stCode,0) = 0 or @stCode in (select value from string_split(stCode,',')) 
end

