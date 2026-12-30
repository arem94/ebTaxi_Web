Create proc [dbo].[Node_Api_Panel_Report_Shift]
(@shiftCode int, 
@startTime datetime2(7),
@endTime datetime2(7),
@status  int,
@shiftGroupCodes varchar(500),
@driverCode int,
@userCode int,
@offset int,
@pageSize int
)
as
begin

	
	
	declare @startDateStr char(10) = dbo.node_2ShamsiDate(@startTime)
	declare @endDateStr char(10) = dbo.node_2ShamsiDate(@startTime)

	declare @startTimeStr char(8) 
	declare @endTimeStr char(8) 

	declare @numerOfDayFromStart int 
	declare @maxDayCycle int
	
	declare @stCode int

	declare @dayNumber int 
	select @numerOfDayFromStart = DATEDIFF(day,createDate,@startTime),@startTimeStr=startTime,@endTimeStr = endTime,@stCode = stCode from tblShiftHeader where id = @shiftCode
	
	select @maxDayCycle = max(dayNumber) from tblShiftPattern where shiftCode = @shiftCode
	
	select @dayNumber = @numerOfDayFromStart%@maxDayCycle
	set @dayNumber = @dayNumber + 1

	select * from (
		select
			isnull(t1.taxiCode,isnull(t2.taxiCode,t3.taxiCode)) as driverCode,--count(*)
			t6.shiftGroupCode as shiftGroupCode,
			tblShiftGroups.shiftGroupName,
			isnull(t2.c1 ,0) as tripCount,
			isnull(t1.c1 ,0) as inStCount,
			case when isnull(t1.c1,0) = 0 and t3.taxiCode is not null then 'عدم حضور'
				 when isnull(t2.c1,0) = 0 and t3.taxiCode is not null then 'حضور بدون انجام سفر'
				 when t3.taxiCode is not null then 'حضور'
				 when isnull(t2.c1,0) = 0 and t3.taxiCode is null then 'حضور بدون شیفت بدون انجام سفر'
				 else  'حضور بدون شیفت با انجام سفر' end as statusStr,


			case when isnull(t1.c1,0) = 0 and t3.taxiCode is not null then -1
				 when isnull(t2.c1,0) = 0 and t3.taxiCode is not null then 0
				 when t3.taxiCode is not null then 1
				 when isnull(t2.c1,0) = 0 and t3.taxiCode is null then 2
				 else  3 end as [status],
		 forcePresence,
		 forceAbsence ,
		 concat(name,' ',Family) as drvName,
		 mobile as drvMobile,
		 natCode

		from (
			select taxiCode,smartCode,count(*) as c1 from  StRegister
			where 
			StationCode = @stCode
			and (StrIndate >= @startDateStr and strInDate <= @endDateStr)
			and (strInTime >= @startTimeStr and StrInTime <= @endTimeStr)
			group by taxiCode,smartCode
		) t1
		full outer join (
			select taxiCode,hoshCode as smartCode,count(*) as c1 from  Contacts 
			where 
			stCode = @stCode
			and (contDate >= @startDateStr and contDate <= @endDateStr)
			and (contTime >= @startTimeStr and contTime <= @endTimeStr)
			group by taxiCode ,hoshCode
		) as  t2 on  t1.taxiCode = t2.taxiCode 
		full outer join (
			select driverCode as taxiCode,smartCode,shiftGroupCode
			from tblShiftGroupDrv
			where  driverCode in (	
				select driverCode from tblShiftPattern 
				left outer join tblShiftGroupDrv on tblShiftGroupDrv.shiftGroupCode  = tblShiftPattern.shiftGroupCode 
				where shiftCode = @shiftCode
				and @dayNumber = dayNumber
			)
			and archiveDate is null
			group by driverCode,shiftGroupCode,smartCode
		) t3 on isnull(t1.taxiCode,isnull(t2.taxiCode,t3.taxiCode))  = t3.taxiCode 
			and	isnull(t1.smartCode,isnull(t2.smartCode,t3.smartCode)) = t3.smartCode

		left outer join tblShiftPattern t4 on t4.shiftGroupCode = t3.shiftGroupCode and dayNumber = @dayNumber
		left outer join drivers on isnull(t1.smartCode,isnull(t2.smartCode,t3.smartCode)) = parNo
		left outer join tblShiftGroupDrv t6 on parNo = t6.smartCode and t6.driverCode = isnull(t1.taxiCode,isnull(t2.taxiCode,t3.taxiCode)) 
		left outer join tblShiftGroups on  t6.shiftGroupCode = tblShiftGroups.id
		where 

		(isnull(@driverCode,0) <> 0 and isnull(t1.taxiCode,isnull(t2.taxiCode,t3.taxiCode)) = @driverCode)
		or isnull(t3.shiftGroupCode,t6.shiftGroupCode) in (SELECT value FROM OPENJSON(@shiftGroupCodes))
		or (isnull(@driverCode,0) = 0 and (len(@shiftGroupCodes)<3 or @shiftGroupCodes is null))
	) a 
	where isnull(@status,100) = 100 or @status = status  or (@status = 2 and status = 3)
	order by driverCode  desc 
	OFFSET @Offset*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY

end