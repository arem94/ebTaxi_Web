Create proc [dbo].[Node_Api_Panel_IO_Point_ReportServiceCountPerMonth]
 @companyCode int
,@lineCode int
,@userCode int
,@year  int
,@fromCode int = null
,@toCode int = null
,@offset int
,@sortColumn int
,@sortDirection varchar(10)

AS
BEGIN

	declare @pageSize int = 20
	if @offset = -1 
	begin
		set @pageSize = 100000
		set @offset = 0
	end
	else
		set @pageSize = 20

	select 
	khName as lineName,
	codeInLine as drv3Code,
	khat2  as driverCode,
	dbo.Node_GetDriverPlaqueStr(khat2) as plaque,
	isnull(a1.sumMonth1,0) sumMonth1,
	isnull(a1.sumMonth2,0) sumMonth2,
	isnull(a1.sumMonth3,0) sumMonth3,
	isnull(a1.sumMonth4,0) sumMonth4,
	isnull(a1.sumMonth5,0) sumMonth5,
	isnull(a1.sumMonth6,0) sumMonth6,
	isnull(a1.sumMonth7,0) sumMonth7,
	isnull(a1.sumMonth8,0) sumMonth8,
	isnull(a1.sumMonth9,0) sumMonth9,
	isnull(a1.sumMonth10,0) sumMonth10,
	isnull(a1.sumMonth11,0) sumMonth11,
	isnull(a1.sumMonth12,0) sumMonth12,
	isnull(a1.sumAllMonth,0) sumAllMonth
	from CarKhat 
	left outer join khat on khatId = khCode
	left outer join (
		select
		sum(case when [month]= 1 then 1 else 0 end) as sumMonth1,
		sum(case when [month]= 2 then 1 else 0 end) as sumMonth2,
		sum(case when [month]= 3 then 1 else 0 end) as sumMonth3,
		sum(case when [month]= 4 then 1 else 0 end) as sumMonth4,
		sum(case when [month]= 5 then 1 else 0 end) as sumMonth5,
		sum(case when [month]= 6 then 1 else 0 end) as sumMonth6,
		sum(case when [month]= 7 then 1 else 0 end) as sumMonth7,
		sum(case when [month]= 8 then 1 else 0 end) as sumMonth8,
		sum(case when [month]= 9 then 1 else 0 end) as sumMonth9,
		sum(case when [month]= 10 then 1 else 0 end) as sumMonth10,
		sum(case when [month]= 11 then 1 else 0 end) as sumMonth11,
		sum(case when [month]= 12 then 1 else 0 end) as sumMonth12,
		sum(case when isnull([month],0)>0 then 1 else 0 end) as sumAllMonth,
		driverCode,
		drv3Code,
		khName as lineName,
		[year]
		from 
			(select khName,codeInLine as drv3Code,khat2  as driverCode,cast(substring(ContDate,6,2) as int) as [month]	,cast(substring(ContDate,1,4) as int) as [year]	
			 from  CarKhat
			 left outer join khat on khatId = khCode
			 left outer join Contacts on taxiCode = khat2 and KhodroCode = CarId
			 where toDate is null 
			 and (isnull(@fromCode,0)=0 or khat2 >=@fromCode )
			 and (isnull(@toCode,0)=0 or khat2<=@toCode)
			 and(isnull(@lineCode,0)=0 or Khat.KhCode=@lineCode)) a
	group by driverCode,drv3Code,khName,[year] ) a1
	on a1.driverCode = CarKhat.Khat2 and a1.[year] = @year

	where toDate is null 
	and isnull([year],@year) = @year
	and (isnull(@fromCode,0)=0 or khat2 >=@fromCode )
	and (isnull(@toCode,0)=0 or khat2<=@toCode)
	and (isnull(@lineCode,0)=0 or Khat.KhCode=@lineCode)
	order by 
		 case when @sortColumn = 0  and @sortDirection = 'DESC' then khat2  end DESC, 
		 case when @sortColumn = 1  and @sortDirection = 'DESC' then sumMonth1   end DESC,
		 case when @sortColumn = 2  and @sortDirection = 'DESC' then sumMonth2   end DESC,
		 case when @sortColumn = 3  and @sortDirection = 'DESC' then sumMonth3   end DESC,
		 case when @sortColumn = 4  and @sortDirection = 'DESC' then sumMonth4   end DESC,
		 case when @sortColumn = 5  and @sortDirection = 'DESC' then sumMonth5   end DESC,
		 case when @sortColumn = 6  and @sortDirection = 'DESC' then sumMonth6   end DESC,
		 case when @sortColumn = 7  and @sortDirection = 'DESC' then sumMonth7   end DESC,
		 case when @sortColumn = 8  and @sortDirection = 'DESC' then sumMonth8   end DESC,
		 case when @sortColumn = 9  and @sortDirection = 'DESC' then sumMonth9   end DESC,
		 case when @sortColumn = 10 and @sortDirection = 'DESC' then sumMonth10  end DESC, 
		 case when @sortColumn = 11 and @sortDirection = 'DESC' then sumMonth11  end DESC, 
		 case when @sortColumn = 12 and @sortDirection = 'DESC' then sumMonth12  end DESC, 
		 case when @sortColumn = 13 and @sortDirection = 'DESC' then sumAllMonth end DESC,
	     case when @sortColumn = 0  and @sortDirection = 'ASC'  then khat2  end asc, 
		 case when @sortColumn = 1  and @sortDirection = 'ASC'  then sumMonth1   end asc,
		 case when @sortColumn = 2  and @sortDirection = 'ASC'  then sumMonth2   end asc,
		 case when @sortColumn = 3  and @sortDirection = 'ASC'  then sumMonth3   end asc,
		 case when @sortColumn = 4  and @sortDirection = 'ASC'  then sumMonth4   end asc,
		 case when @sortColumn = 5  and @sortDirection = 'ASC'  then sumMonth5   end asc,
		 case when @sortColumn = 6  and @sortDirection = 'ASC'  then sumMonth6   end asc,
		 case when @sortColumn = 7  and @sortDirection = 'ASC'  then sumMonth7   end asc,
		 case when @sortColumn = 8  and @sortDirection = 'ASC'  then sumMonth8   end asc,
		 case when @sortColumn = 9  and @sortDirection = 'ASC'  then sumMonth9   end asc,
		 case when @sortColumn = 10 and @sortDirection = 'ASC'  then sumMonth10  end asc, 
		 case when @sortColumn = 11 and @sortDirection = 'ASC'  then sumMonth11  end asc, 
		 case when @sortColumn = 12 and @sortDirection = 'ASC'  then sumMonth12  end asc, 
		 case when @sortColumn = 13 and @sortDirection = 'ASC'  then sumAllMonth end asc
	OFFSET isnull(@Offset,0) ROWS FETCH NEXT @pageSize ROWS ONLY

end


