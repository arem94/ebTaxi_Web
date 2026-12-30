Create proc [dbo].[Node_Api_Driver_Turnover] 
@driverCode bigInt ,
@carCode bigInt ,
@smartCode bigInt,
@natCode varchar(10)

as
begin
	declare @fromDate varchar(10) 
	declare @toDate varchar(10)


	set @fromDate = dbo.Node_2ShamsiDate(DateAdd(dd,-7,GetDate()))
	set @toDate = dbo.Node_2ShamsiDate(getDate())

	declare @sdct int 
	select @sdct = showDriverCommissionTurnOver from Savabet 

	select uuid as tripUuid,encryptId as trackingCode,saveTime,cast(credit*dbo.GetCurrencyExchangeRate() as int) credit,cast(debit*dbo.GetCurrencyExchangeRate() as int)as debit,comment from (
	 select  ContId as tripCode,dbo.Node_2DateTime(SendDate,SendTime)  as saveTime,' پورسانت سرويس  - '+' به مقصد '+maghsad+' کرایه '+cast(MabSer as varchar(10)) as comment,floor(ROUND(((isnull(MabSer,0)*per)/100),3)) as debit ,(isnull(MabSer,0)-isnull(MabSer,0)) as credit 
	 from contacts  where Status=1 and (isnull(per,0)<>0) 
	 and taxicode=@driverCode
	  and SendDate >= @fromDate
	  and SendDate <= @toDate
	  and KhodroCode= @carCode
	  and isnull(@sdct,0) = 1 
	 union all
	 select  ContId as tripCode,dbo.Node_2DateTime(SendDate,SendTime)  as saveTime,' آبونمان  سرويس  - '+' به مقصد '+maghsad+' کرایه '+cast(MabSer as varchar(10)) as comment,isnull(MabDebit,0) as debit ,(isnull(MabSer,0)-isnull(MabSer,0)) as credit 
	 from contacts  where Status=1 
	 and taxicode=@driverCode
	  and SendDate >=@fromDate
	  and SendDate <= @toDate
	 and isnull(MabDebit,0)<>0 
	  and KhodroCode= @carCode
	 union all
	 select  TaxiCode as tripCode,dbo.Node_2DateTime(SHsDate,'00:00:00')  as saveTime ,' آبونمان  روزانه  ' as comment,isnull(SMablagh,0) as debit ,(isnull(SMablagh,0)-isnull(SMablagh,0)) as credit 
	 from SHsanadDay inner join SdsanadDay on(ShCode=ShId) where TaxiCode=@driverCode
	  and SHsDate >= @fromDate
	  and SHsDate <= @toDate
	  and KhodroCode= @carCode
	 union all
	select  ContId as tripCode,dbo.Node_2DateTime(SendDate,SendTime)  as saveTime,' تخفيف سرويس  - '+maghsad+' '+' به مقصد '+maghsad+' کرایه '+cast(MabSer as varchar(10)) as comment,(isnull(MabSer,0)-isnull(MabSer,0)) as debit,floor(ROUND(dbo.GetDiscountService(mabser,PerDiscount,MaxDiscount),3)) as credit 
	 from contacts  where Status=1 and isnull(PerDiscount,0)<>0
	 and taxicode=@driverCode
	  and SendDate >= @fromDate
	  and SendDate <= @toDate
	  and KhodroCode= @carCode
	 union all
	 select  MId as tripCode,dbo.Node_2DateTime(SabtDate,sabttime)  as saveTime,sharh as comment,mab as debit,(mab-mab) as credit 
	 from CreditDebit  where mtype=1  and isnull(expired,0)=0 
	 and CarCode=@driverCode
	  and SabtDate >= @fromDate
	  and SabtDate <=@toDate
	  and Khodcode= @carCode
	 union all
	 select  MId as tripCode,dbo.Node_2DateTime(SabtDate,sabttime)  as saveTime,sharh as comment,(mab-mab) as debit,mab as credit 
	 from CreditDebit  where mtype=2  and isnull(expired,0)=0 
	 and CarCode=@driverCode
	  and SabtDate >= @fromDate
	  and SabtDate <=@toDate
	  and Khodcode= @carCode
	 ) as a
	 left outer join Contacts on a.tripCode = ContId
	 order by saveTime desc

 end