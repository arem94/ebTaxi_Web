		
	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate))) 
	declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromDate)))
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 
	declare @toTimeStr char(8) =  dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toDate))) 

    
    select shekId as complaintCode ,
	taxiCode as driverCode,
	drvName,
	taxiPlak as plaque,
	ShektypeSharh as complaintTypeStr,
	Sheksharh as complaintDesc,
	shekDate as saveDate,
	shekTime as saveTime,
	ResidegiDate as handleDate,
	LmoshName as custName,
	LMoshTel as custTel,
	ShMob as custMobile,
	result ,
	Addr as oAddress,
	maghsad as dAddress,
	Peygirikonande as handlingUserName,
	carType,
	tripCode,
	resTozih as resultStr
	from Shekayat 
	left outer join ShekTypes on shekCode = sheKtypeId
	where (
		isnull(@searchTerm,'') = ''
		or(Sheksharh  like '%'+@searchTerm+'%')
		or(LmoshName  like '%'+@searchTerm+'%')
		or(LMoshTel  like '%'+@searchTerm+'%')
		or(Addr  like '%'+@searchTerm+'%')
		or(Peygirikonande  like '%'+@searchTerm+'%')
	)
    and(@toDate is null or (concat(@toDateStr,' ',@toTimeStr) >= concat(ShekDate,' ',ShekTime)))
	and(@fromDate is null or (concat(@fromDateStr,' ',@fromTimeStr) <= concat(ShekDate,' ',ShekTime)))

    and((isnull(@driverCode,0)=0)or(TaxiCode=@driverCode))
    and((isnull(@smartCode,0)=0)or(hoshcode=@smartCode))

	order by ShekId desc 
	OFFSET @Offset*@pageSize ROWS FETCH NEXT @pageSize ROWS ONLY