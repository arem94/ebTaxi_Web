Create proc [dbo].[APIDriverCancelTrip](
    @contid int,
    @cancelType int,
    @driverCode int
)
as
begin
    declare @cid int
    declare @ServiceFinish int
    declare @OperatorAcept int
    declare @imei varchar(25)
	declare @cancelTypeStr varchar(200)


    select @ServiceFinish=ServiceFinish, @OperatorAcept=OperatorAcept,@cancelTypeStr=Type
    from CancelType
    where id=@cancelType

    if(  isnull(@OperatorAcept,0)=0 )
    begin
        if (isnull(@ServiceFinish,0)=1) 
	    begin
            update Contacts set status=6 ,dest=' کنسل توسط راننده '+@cancelTypeStr
            ,Finished=1
            ,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
            ,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
            where contid=@contid


            set @imei=dbo.GetIMEITaxi(@driverCode)


            insert into AndroidMes
                (CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,Taxicode)
            values(
                    @driverCode
            , '0'
            , 1
            , '3^'+'سرویس طبق  درخواست شما لفو گردید'
            , dbo.FN_MiladiToShamsi(GETDATE())
            , convert(char(8),CONVERT(time,GETDATE())) 
            , @imei
            , @driverCode
            )
        end
        else
        if (isnull(@ServiceFinish,0)=0) 
        begin
            update Contacts set status=6 ,dest=' کنسل توسط راننده '+@cancelTypeStr
            ,Finished=1
            ,Finishdate=dbo.FN_MiladiToShamsi(GETDATE())
            ,FinishTime=convert(char(8),CONVERT(time,GETDATE())) 
            where contid=@contid

            insert into Contacts
                (ContDate,ContTime,MoshCode,StCode,Status,UserId,SerType,CarType,Dest,priority
                ,Canceled,sharh,PcName,Eshcode,TrafficPlan,PerDiscount,IMEIC,FromLat,FromLon,Tolat,ToLon,Per,MaxDiscount
                ,maghsad,St3,Mabdef,maghsad2,stcode2,PayType,stoptime,toLat2,toLng2,masafat,qCode)
            select ContDate, ContTime, MoshCode, StCode, 0, UserId, SerType, CarType, 'ارسال سریع', priority
            , Canceled, sharh, PcName, Eshcode, TrafficPlan, PerDiscount, IMEIC, FromLat, FromLon, Tolat, ToLon, Per, MaxDiscount
            , maghsad, St3, Mabdef, maghsad2, stcode2, PayType, stoptime, toLat2, toLng2, masafat, qCode
            from contacts
            where contid=@contid

            set @imei=dbo.GetIMEITaxi(@driverCode)
            insert into AndroidMes
                (CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,Taxicode)
            values(
                    @driverCode
            , '0'
            , 1
            , '3^'+'سرویس طبق  درخواست شما لفو گردید'
            , dbo.FN_MiladiToShamsi(GETDATE())
            , convert(char(8),CONVERT(time,GETDATE())) 
            , @imei
            , @driverCode
            )
        end
    end 
    else
    begin
        select top 1
            @cid=contid
        from Contacts
        where Canceled=@contid
        if isnull(@cid,0)=0
        begin
            insert into Contacts
                (ContDate,
                ContTime,
                MoshCode,
                StCode,
                Status,
                UserId,
                SerType,
                CarType,
                Dest,
                sharh,
                priority,
                Canceled,
                SharhInSms,
                EshCode,
                cancelType)

            select top 1
                ContDate,
                ContTime,
                MoshCode,
                StCode,
                0,
                0,
                SerType,
                CarType,
                Dest,
                '('+'کنسل'+cast( @driverCode as varchar)+' ' +')'+ ':('+ (select top 1
                    [type]
                from CancelType
                where id=@cancelType)+')' sharh
            , 1 priority
            , @contid as Canceled,
                1 SharhInSms,
                EshCode,
                @cancelType as cancelType
            from Contacts
            where  contid= @contid
        end
    end
end

