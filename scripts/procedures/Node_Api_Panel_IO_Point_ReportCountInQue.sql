Create proc [dbo].[Node_Api_Panel_IO_Point_ReportCountInQue]
 @companyCode int
,@userCode int
,@stCode int
,@offset int
AS
BEGIN
	
	select *,(select top 1 stRInTime from StRegisterTemp where StationCode = stCode order by stRId desc) as lastEnterInLine from (
	select  
	KhName as lineName,
	stName, 
	StationCode as stCode,
	count(StRId) as queCount
	from StRegisterTemp  
	left outer join Stations on(StId=StationCode)
	left outer join  Khat on(KhCode=Stations.lineCode)
	where
	 StRegisterTemp.StRId is not null
	 and(isnull(@stCode,0)=0 or StationCode=isnull(@stCode,0))
	 and Khat.lineType=3
	 and StrOutDate is null
	 and isnull(taxiCode,0) >0
	 group by 
    	StationCode,KhName ,StName
	)
	as a 

	order by StName 

	
	
end

