Create proc [dbo].[Node_Api_Driver_Station_Turns]
@driverCode bigint,
@carCode bigint,
@smartCode bigInt,
@companyCode int=1,
@sortType int = 0
As
Begin

	declare @last10day char(10) = dbo.Node_2ShamsiDate(dateAdd(day,-10,getDate()))
    declare @lineCode int
    set @lineCode =dbo.GetLineFromDriverCode(@driverCode)
	declare @lat numeric(18,6)
	declare @lng numeric(18,6) 
	select @lat =lat,@lng = lon from  Lastlatlon where taxiCod = @driverCode

	select 
		StationCode stCode,
		tedad drCount,
		modat lwTime,--longest waiting time
		dbo.Node_GetStRegList(StationCode)  drCodeList,
		stName,tripCount
	from (
		select 
			isnull(b.StationCode, Stations.StId) as StationCode,
			isnull(b.tedad,0) as tedad,

			(select count(*) from ContactsTemp where contDate > @last10day and stCode = Stations.StId) as tripCount,
			(select AVG(ABS(DATEDIFF(minute,StrInTime,conttime))) from  ContactsTemp  left outer join StRegister on tripCode = contid where contDate >@last10day and stCode  = Stations.StId   ) as modat,
			(select count(*) from  
				(select top 500 * from  StRegister where strInDate > @last10day and taxiCode = @driverCode order by strid desc) as a 
			where a.StationCode =  Stations.StId ) as favorate,

			Stations.stName as stName,
			Stations.Lat as lat,
			Stations.Long as lng,
			dbo.DistanceFast(lat,Long,@lat,@lng) as distance

		from Stations
		left outer join (
				select StationCode,
					   count(*) as tedad,
					   b.StrIndate as StrInDate,
						(select min(cast(substring(StrInTime,4,2) as int)+cast(substring(StrInTime,1,2) as int ) *60 )
						from StRegister
						where 
						StrInDate > @last10day
						and StrOutDate is null 
						and b.StationCode=StRegister.StationCode) waitingTime
						
				from StRegister b 
				where StrInDate > @last10day
						and StrOutDate is null 
		     	group by StationCode,StrIndate
		
		) b on b.StationCode = Stations.StId
		where companyCode=@companyCode
		and isnull(displayForDriver,1)=1
	) c
--	where 
--	modat >= 0
--	and modat < 1000
    
	order by 
		case @sortType 
			when 0 then StationCode 
			when 1 then distance
			when 2 then tedad 	
		end asc
		,
		case @sortType 
			when 3 then tripCount
			when 4 then favorate
		end desc

end