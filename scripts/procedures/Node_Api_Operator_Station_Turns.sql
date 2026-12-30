Create proc [dbo].[Node_Api_Operator_Station_Turns]
@opCode int = -1	
As
Begin
	select 
	stId stCode,
	tedad drCount,
	stName,
	isnull(modat,0) lwTime,--longest waiting time
	dbo.Node_GetStRegList(StationCode)  drCodeList
	from stations left outer join (
		select 
		StationCode,
		tedad,
		case when strindate>=fromMin then  strindate-fromMin 
			 when fromMin-strindate<4 then  strindate-fromMin 
			 when StrInDate1>=dbo.FN_MiladiToShamsi(GETDATE()) then strindate-fromMin 
			 when StrInDate1<dbo.FN_MiladiToShamsi(GETDATE()) then 1440+strindate-fromMin 
		end as modat 
		from (
			select StationCode,
				   count(*) as tedad,
				   b.StrIndate as StrInDate1,
				   (select sum(cast(substring(StrInTime,4,2) as int)+cast(substring(StrInTime,1,2) as int ) *60 )
					from StRegister
					where StrOutDate is null 
					and b.StationCode=StRegister.StationCode) fromMin,
					
					(select sum(substring(convert(char(8),CONVERT(time,GETDATE())) ,4,2)+(substring(convert(char(8),CONVERT(time,GETDATE())) ,1,2))*60 )
					from StRegister 
					where StrOutDate is null 
					and b.StationCode=StRegister.StationCode) strindate
			from StRegister b where StrOutDate is null 
	     	group by StationCode,StrIndate
		
			) b 
	) c on c.stationCode = stations.StId
end