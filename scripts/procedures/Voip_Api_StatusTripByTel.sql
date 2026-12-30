Create  proc [dbo].[Voip_Api_StatusTripByTel]
    @tel varchar(10)
---with 0
AS
BEGIN
    declare @ParNo varchar(10)
    declare @str int

    declare @taxiCode int
    declare @contid int
    declare @contid4 int
    declare @contid5 int
    declare @contidId int
    declare @mobile varchar(11)
    declare @khatId int
    declare @moshcode int


    declare @status int
    declare @moshid int
    declare @contid1 int
    declare @contid2 int
    declare @contid3 int
    declare @contid6 int
    declare @contidNew int
    declare @contidMosh int
    declare @Pelak varchar(50)
    declare @cnt int


    declare @lockCount int

    select @lockCount=count(MLId)
    from MoshLock
    where MoshTel=@tel and isnull(IsArc,0)=0

    ----'مشترک قفل شده است'
    if ISNULL(@lockCount,0)>0   set @str=7

    select @cnt=count(contid)
    from Contacts
    where 
		(moshcode in (select MoshId
        from Moshtarek
        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE())) and contdate=dbo.FN_MiladiToShamsi(GETDATE()) and isnull(finished,0)=0 and status=0 and isnull(taxicode,0)=0)
        or
        (moshcode in(select MoshId
        from Moshtarek
        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE())) and contdate=dbo.FN_MiladiToShamsi(GETDATE()) and isnull(finished,0)=0 and status=1 and isnull(taxicode,0)>0)

    if @cnt>0
	begin

        set @status=2
        --Moshtarak

        select top 1
            @moshid= moshid
        from Moshtarek
        where MoshTel=@tel
        order by moshid desc

        --	  select @contidMosh=count (*) from Moshtarek where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE())


        if @moshid>0		set @status=2	 else 	    set @status=-1

        if @status=2
	  begin
            declare @stCode int

            if @cnt=1
				  begin

                select @contid2=Countcontid, @contidId=contid, @khatId=(select isnull(taxicode,0)
                    from Contacts
                    where contid=a.contid) 
						 , @stCode=(select isnull(stCode,0)
                    from Contacts
                    where contid=a.contid)
                from(
						select count(isnull(Contacts.contid,0)) Countcontid, (isnull(Contacts.contid,50))contid
                    from Contacts
                        left outer join Moshtarek on Contacts.MoshCode = Moshtarek.MoshId
                    where  MoshCode=MoshId and contdate=dbo.FN_MiladiToShamsi(GETDATE())
                        and isnull(finished,0)=0 and status=0 and isnull(taxicode,0)=0 and
                        moshcode in(select MoshId
                        from Moshtarek
                        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE()))
                        and contdate=dbo.FN_MiladiToShamsi(GETDATE())
                    group by contid)a
                if @contid2>0  set @str=4--'مسافر در انتظار راننده است' 

                select @contid3=Countcontid, @contidId=contid, @khatId=(select isnull(taxicode,0)
                    from Contacts
                    where contid=a.contid)  
						, @stCode=(select isnull(stCode,0)
                    from Contacts
                    where contid=a.contid)
                from(
						select count(isnull(Contacts.contid,0)) Countcontid, (isnull(Contacts.contid,0))contid
                    from Contacts
                        left outer join Moshtarek on Contacts.MoshCode = Moshtarek.MoshId
                    where  MoshCode=MoshId and contdate=dbo.FN_MiladiToShamsi(GETDATE())
                        --	and [dbo].[GetDriverAcceptTime](contdate,CONVERT(time,GETDATE()))<120
                        and isnull(finished,0)=0 and status=1 and isnull(taxicode,0)>0 and
                        moshcode in(select MoshId
                        from Moshtarek
                        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE()))
                        and contdate=dbo.FN_MiladiToShamsi(GETDATE())
                    group by contid)a
                if @contid3>0  set @str=5--'مسافر در حال سرویس' 






                select @pelak=isnull(p3,'')+''+isnull(ph,'')+''+isnull(p2,'')+'ایران'+ISNULL(Piran,'') ,
                    @mobile=isnull(MobCar,MobGPS)
                from khodro left outer join DrvCar on(Carcode=Id)
                    left outer join CarKhat on(CarId=Id)
                where 
						khodro.imei is not null and Khat2=@khatId
                    and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))

            end
					else
					begin


                select @contid2=count(*)
                from (
						 select count(isnull(Contacts.contid,0)) n, (isnull(Contacts.contid,0)) m
                    from Contacts
                        left outer join Moshtarek on Contacts.MoshCode = Moshtarek.MoshId
                    where ( MoshCode in(select MoshId
                        from Moshtarek
                        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE())) and contdate=dbo.FN_MiladiToShamsi(GETDATE())
                        and (isnull(finished,0)=0 and status=0 and isnull(taxicode,0)=0) )


                        or (  MoshCode in(select MoshId
                        from Moshtarek
                        where moshtel=@tel and UserDate=dbo.FN_MiladiToShamsi(GETDATE())) and contdate=dbo.FN_MiladiToShamsi(GETDATE())

                        and isnull(finished,0)=0 and status=1 and isnull(taxicode,0)>0 )
                    group by contid )a
                if @contid2>0  set @str=''--'مسافر در انتظار راننده است' 


            end
            if @contid2>0		set @contidNew=@contid2
				else
			if @contid3>0		set @contidNew=@contid3
        end
    end
	else
		begin
        select @ParNo=ParNo
        from Drivers
        where mobile='0'+@tel
        select @taxiCode=taxicode
        from Contacts
        where hoshcode=@ParNo

        if @ParNo>0 
			begin
            set @status=1
            --Driver


            select @contid= count(isnull(Contacts.contid,0)), @contidId=(isnull(Contacts.contid,0)), @moshcode=isnull(moshcode,0)
            from Contacts
                left join Drivers on (Contacts.hoshcode = Drivers.ParNo)
            where ParNo=@ParNo and contdate=dbo.FN_MiladiToShamsi(GETDATE()) and

                finished=0
            group by contid,MoshCode
            if @contid>0  set @str=1---'راننده در حال سرویس' 


            select @contid4= count(isnull(Contacts.contid,0)), @contidId=(isnull(Contacts.contid,0)), @moshcode=isnull(moshcode,0)
            from Contacts
                left join Drivers on (Contacts.hoshcode = Drivers.ParNo)
            where ParNo=@ParNo and contdate=dbo.FN_MiladiToShamsi(GETDATE()) and
                finished=1
            group by contid,MoshCode
            if @contid4>0  set @str=2--'سرویس راننده اتمام یافته است' 

            select top 1
                @mobile= MoshTel
            from Moshtarek
            where MoshId=@moshcode



        end
    --------************************************************************------------------------
    end

    select @status serviceType, isnull(@str,0) serviceStatus, isnull(@contidNew,0) serviceCount, isnull(@contidId,0) serviceCode, isnull(@mobile,0) phone
	, isnull(@khatId,0) khatId, isnull(@Pelak,0) pelak, isnull(@stCode,0) station
    for json path

    END