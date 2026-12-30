Create proc [dbo].[Node_Api_Panel_Report_StCountInQue]
 @companyCode int
,@userCode int
,@stCode int
AS
BEGIN
	
	select 
		stations.stName,
		isnull(a.queCount,0) as queCount,
		lineCode as lineName,
		stId as stCode,
		(select top 1 stRInTime from StRegisterTemp where StationCode = stCode order by stRId desc) as lastEnterInLine 
	from  stations 
	left outer join (
		select  
			StationCode as stCode,
			count(StRId) as queCount
		from StRegisterTemp  
		where
		 StRegisterTemp.StRId is not null
		-- and Khat.lineType=3
		 and StrOutDate is null
		 and isnull(taxiCode,0) >0
		 group by 
			StationCode
	) a on StId = stCode 
	where (isnull(@stCode,0)=0 or stId=isnull(@stCode,0))

	order by stations.stId  
	
	
end

