Create FUNCTION [dbo].[Node_Address2StCode](@address varchar(22))
RETURNS int
BEGIN
	    
	declare @bigWord1 varchar(20)
	declare @bigWord2 varchar(20)
	declare @bigWord3 varchar(20)
	declare @bigWord4 varchar(20)
	declare @bigWord5 varchar(20)

	select top 1 @bigWord1 = value from (select value,ROW_NUMBER() over (order by len(value) desc) as rowNum from  String_Split(@address, ' ')) a where rowNum = 1
	select top 1 @bigWord2 = value from (select value,ROW_NUMBER() over (order by len(value) desc) as rowNum from  String_Split(@address, ' ')) a where rowNum = 2
	select top 1 @bigWord3 = value from (select value,ROW_NUMBER() over (order by len(value) desc) as rowNum from  String_Split(@address, ' ')) a where rowNum = 3
	select top 1 @bigWord4 = value from (select value,ROW_NUMBER() over (order by len(value) desc) as rowNum from  String_Split(@address, ' ')) a where rowNum = 4
	select top 1 @bigWord5 = value from (select value,ROW_NUMBER() over (order by len(value) desc) as rowNum from  String_Split(@address, ' ')) a where rowNum = 5


	declare @lastSt int = 0 


	select top 1 @lastSt = lastSt  from (
	select lastSt,count(*) as [count]
	from (select top 50000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
	where moshAddr like '%'+ @address +'%' 
	and lastSt <> 100
	group by lastSt  
	) a order by [count] desc

	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 200000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where 	 lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		 and (isnull(@bigWord2,'') = '' or moshAddr like '%'+@bigWord2+'%')
		 and (isnull(@bigWord3,'') = '' or moshAddr like '%'+@bigWord3+'%')
		 and (isnull(@bigWord4,'') = '' or moshAddr like '%'+@bigWord4+'%')
		 and (isnull(@bigWord5,'') = '' or moshAddr like '%'+@bigWord5+'%')

		group by lastSt  
		) a order by [count] desc
	end
	

	
	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 200000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		 and (isnull(@bigWord2,'') = '' or moshAddr like '%'+@bigWord2+'%')
		 and (isnull(@bigWord3,'') = '' or moshAddr like '%'+@bigWord3+'%')
		 and (isnull(@bigWord4,'') = '' or moshAddr like '%'+@bigWord4+'%')

		group by lastSt  
		) a order by [count] desc
	end

	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 200000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		 and (isnull(@bigWord2,'') = '' or moshAddr like '%'+@bigWord2+'%')
		 and (isnull(@bigWord3,'') = '' or moshAddr like '%'+@bigWord3+'%')

		group by lastSt  
		) a order by [count] desc
	end

	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 200000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		 and (isnull(@bigWord2,'') = '' or moshAddr like '%'+@bigWord2+'%')

		group by lastSt  
		) a order by [count] desc
	end
	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 200000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		group by lastSt  
		) a order by [count] desc
	end

	if(@lastSt=0)
	begin
		select top 1 @lastSt = lastSt  from (
		select lastSt,count(*) as [count]
		from (select top 500000 * from Moshtarek where lastSt <>100 order by moshid desc) as a 
		where lastSt <> 100
		 and moshAddr like '%'+ @bigWord1 +'%' 
		 and (isnull(@bigWord2,'') = '' or moshAddr like '%'+@bigWord2+'%')
		 and (isnull(@bigWord3,'') = '' or moshAddr like '%'+@bigWord3+'%')
		 and (isnull(@bigWord4,'') = '' or moshAddr like '%'+@bigWord4+'%')
		 and (isnull(@bigWord5,'') = '' or moshAddr like '%'+@bigWord5+'%')
		group by lastSt  
		) a order by [count] desc
	end

	if(@lastSt=0)
		set @lastSt = 100

	return @lastSt

END;