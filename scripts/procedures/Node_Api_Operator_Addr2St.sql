Create proc [dbo].[Node_Api_Operator_Addr2St]
    @address varchar(200)='',
    @opCode int = 0
AS
BEGIN
    declare @curAddr varchar(200)
    set @curAddr=rtrim(ltrim(@Address))
    --    set @curAddr=rtrim(ltrim('ميدان جانباز'))

    declare @curstr  varchar(200)
    declare @curIndex int
    declare @inputLen int
    declare @addresStations varchar(100)=''

    set @inputLen=len(@curAddr)
    set @curIndex=0

    declare @curRow int
    DECLARE @parts TABLE (
        rowNum int,
        isNumber tinyint,
        partStr varchar(100) )
    set @curRow=1
    WHILE @inputLen>@curIndex
    BEGIN
        set @curIndex=@curIndex+1
        set @curstr='';
        WHILE (@inputLen>=@curIndex) and substring(@curAddr,@curIndex,1)<>' '
      BEGIN
            set @curstr=@curstr+substring(@curAddr,@curIndex,1)
            set @curIndex=@curIndex+1
        end
        INSERT @parts
            (rowNum, isNumber,partStr)
        VALUES
            (@curRow, isnumeric(@curstr), @curstr)
        set @curRow=@curRow+1

    END

    declare @rowcounts int
    select @rowcounts=count(rowNum)
    from @parts
    set @curRow=1;

    declare @curTypeN int
    declare @beforeTypeN int
    declare @beforestreet  varchar(100)=''
    declare @Beorebeforestreet  varchar(100)=''

    declare @curStreet varchar(100)
    set @beforeTypeN=-1
    while  @curRow<=@rowcounts
	begin

        select @curStreet=partStr, @curTypeN=isNumber
        from @parts
        where rowNum=@curRow

        if @curTypeN=1 and @beforeTypeN=0 
	  begin
            declare @curNum int
            set @curNum=cast(@curStreet as int)

            if (@curNum % 2) <> 0 
		begin
                select @addresStations= @addresStations+','+cast(stCode as varchar(10))
                from StationKeyWords
                where ((keyWord=@beforestreet ) or(keyWord=@Beorebeforestreet+' '+@beforestreet ) )
                    and haveOdd=1
                    and @curNum>=oddFrom
                    and @curNum<=oddTo
            end
		else
		begin
                select @addresStations= @addresStations+','+cast(stCode as varchar(10))
                from StationKeyWords
                where ((keyWord=@beforestreet ) or(keyWord=@Beorebeforestreet+' '+@beforestreet ) )
                    and haveEven=1
                    and @curNum>=evenFrom
                    and @curNum<=evenTo
            end
        end

        set @beforeTypeN=@curTypeN
        set @Beorebeforestreet=@beforestreet
        set @beforestreet=@curStreet
        set @curRow=@curRow+1
    end
    set @beforestreet  =''
    set @Beorebeforestreet =''

    if isnull(@addresStations,'')<>'' 
	begin
        if substring(@addresStations,1,1)=','
       set @addresStations=substring(@addresStations,2,len(@addresStations)-1)
    end
	else
	begin

        set @curRow=1;
        select @rowcounts=count(rowNum)
        from @parts

        set @beforeTypeN=-1
        set @curTypeN=-1
        while  @curRow<=@rowcounts
		begin

            select @curStreet=partStr, @curTypeN=isNumber
            from @parts
            where rowNum=@curRow

            select @addresStations= @addresStations+','+cast(stCode as varchar(10))
            from StationKeyWords
            where ((keyWord=@curStreet ) or(keyWord=@beforestreet+' '+@curStreet ) )


            set @beforeTypeN=@curTypeN
            set @Beorebeforestreet=@beforestreet
            set @beforestreet=@curStreet
            set @curRow=@curRow+1
        end

        if @addresStations<>'' 
		begin
            if substring(@addresStations,1,1)=','
		   set @addresStations=substring(@addresStations,2,len(@addresStations)-1)
        end
    end
    if ltrim(@addresStations)=''
	  select 0 as StId, ' ' as stname
    else 
    select distinct isnull(StId,0) as stCode, isnull(StName,'') as stName
    from Stations
    where StId 
	  in(select items
    from dbo.Split(@addresStations,','))


 

END
