Create proc [dbo].[Node_Api_Panel_Station_Turns]
@chanel int=0,
@stCode int=0
As
Begin

begin try
	declare @driverInStCount int 
	
	declare @startSt1 int
	declare @startSt2 int
	declare @endSt1 int
	declare @endSt2 int
	
	SELECT @startSt1=isnull(FromSt,0), @endSt1=isnull(ToSt,0),@startSt2=isnull(FromSt2,0),@endSt2=isnull(ToSt2,0)
	FROM [Chanels] where ChId=@chanel
	     	
	select @driverInStCount=  count(*)	 from StRegister b 
			where StrOutDate is null 
			and(( StationCode>=@startSt1  and StationCode<=@endSt1)
			 or(	 StationCode>=@startSt2 and StationCode<=@endSt2))
	
	
	
	
	select StationCode stCode,
	tedad drCount,
	modat lwTime,--longest waiting time
	dbo.Node_GetStRegList(StationCode)  turns,
	stName
	from (
		select 
			isnull(b.StationCode, Stations.StId) as StationCode,
			isnull(b.tedad,0) as tedad,
			case when b.StationCode is null then isnull((select top 1 DATEDIFF(minute,dbo.Node_2DateTime(ContDate,ContTime),GETDATE()) from ContactsTemp where StCode = Stations.StId order by ContDate desc,ContTime desc),-1)
				else waitingTime/60 end as modat ,
			Stations.stName as stName,
			Stations.Lat as lat,
			Stations.Long as lng
		from Stations
		left outer join (
				select StationCode,
					   count(*) as tedad,
					   b.StrIndate as StrInDate,
						(select min(cast(substring(StrInTime,4,2) as int)+cast(substring(StrInTime,1,2) as int ) *60 )
						from StRegister
						where StrOutDate is null 
						and b.StationCode=StRegister.StationCode) waitingTime
						
				from StRegister b 
				where StrOutDate is null 
		     	group by StationCode,StrIndate
		
		) b on b.StationCode = Stations.StId
		) c
		where tedad>0
		and (isnull(@stCode,0)=0 or @stCode=StationCode)
		and(isnull(@chanel,0) = 0 or	(StationCode>=@startSt1  and StationCode<=@endSt1)
				  or(StationCode>=@startSt2 and StationCode<=@endSt2) )
	
	--	modat >= 0
	--	and modat < 1000
		order by StationCode asc
	 end try
	 begin catch
	 end catch
	 return @driverInStCount

end