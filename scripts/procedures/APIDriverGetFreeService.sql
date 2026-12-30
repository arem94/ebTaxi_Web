create  proc [dbo].[APIDriverGetFreeService]
    @usercode INT
AS
BEGIN
    declare @showPassangerName bit = 1
    declare @enableMultyQue tinyInt =0
    declare @freeSerDistance int
    declare @showTimeInFreeService tinyint
    select @freeSerDistance = freeSerDistance, @showTimeInFreeService=isnull(showTimeInFreeService,0)
		 , @enableMultyQue=isnull(EnableMultyQueInService,0) , @showPassangerName =isnull(showPassangerNameInFreeService,0)
    from savabet
    DECLARE @NewLineChar AS CHAR(2) = CHAR(13) + CHAR(10)

    select (SELECT
            case  when isnull(Contactstemp. userid,0)=0 then 0 else 1 end isCall,
            (case when @showTimeInFreeService = 1 then  isnull(contTime,'') else '' end ) as [time],
            Ltrim(Rtrim(Isnull(contactstemp.sharh, ' '))) customerDesc,
            isnull(contid,0) as serviceCode,
            (case when @showPassangerName = 1 then  isnull(moshname,'') else '' end ) as passengerName,
            (case when  isnull(Contactstemp. userid,0)=0 then dbo.getInfoStationService(contid,1,4) else dbo.getInfoStationService(contid,1,2) end) as originAddress,
            --  '['+'ايستگاه:'+' '+Stations.StName+']'+@NewLineChar+isnull(moshaddr,'') as originAddress,


            (case when (isnull(contid,0)=0 and ISNULL(mabdef,0)<>0) then cast(floor(mabdef/10) as varchar(20)) +' '+'تومان'  else dbo.GetPriceDescription(isnull(contid,0)) end) as priceDescription,
            (Isnull(mabdef, 0)*dbo.getCurrencyExchangeRate())  as price,

            (case when  isnull(Contactstemp. userid,0)=0 then dbo.getInfoStationService(contid,2,4) else dbo.getInfoStationService(contid,2,2) end) as destAddress,
            --isnull(maghsad,'') as destAddress,

            stcode ,
            ( CASE 
                 WHEN perdiscount <> 0 THEN 
                 ' هزينه سرويس با احتساب  ' 
                 + Cast(perdiscount AS VARCHAR(5)) 
                 + 
               ' درصد تخفيف محاسبه شده است ' 
                 ELSE '' 
               END ) + case when isnull(SerType,0) = 1 then ' [سرویس در اختیار می باشد] ' else '' end AS [desc]
        FROM contactstemp
            LEFT OUTER JOIN moshtarek
            ON ( moshid = moshcode )
            left outer join Stations on(StId=StCode)
        WHERE  contactstemp.status = 0
            AND Isnull(freeservice, 0) = 1
            AND dbo.Distancecartostation(@usercode, stcode) < @freeSerDistance
            AND dbo.Checklockforeshterak(@usercode, eshcode) = 0
            AND ( ( contactstemp.cartype = 0 )
            OR ( dbo.Getcarclass(@usercode) = contactstemp.cartype ) )
            AND ( ( ( dbo.Getdriversex(@usercode) = 2 )
            AND ( contactstemp.sertype = 2 ) )
            OR ( contactstemp.sertype <> 2 ) )
            AND Isnull(cancelType, 0) = 0
            and ( (@enableMultyQue=0)or(Dbo.GetCarQue(@usercode)=contactstemp.qcode) )
            and(dbo.checkIsValidTraffical(dbo.GetLastKhodId(@usercode),ContId)=1)

        ORDER  BY contid DESC
        for JSON PATH ) as result
END 
