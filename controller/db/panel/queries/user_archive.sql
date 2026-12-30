
	update ManageTaxi.dbo.Users 
    set isArchive = 1,endActivity = getDate()
    where user01 = @userCode
