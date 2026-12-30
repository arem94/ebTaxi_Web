Create  FUNCTION [dbo].[GetDriverCredit] (@driverCode int,@carCode int)
RETURNS varchar(50)  AS  
BEGIN 
  Declare @Result varchar(50)  
  Declare @Bed numeric(18,0)  
  Declare @Bes numeric(18,0)  
  Declare @BedAll numeric(18,0)  
  Declare @BesAll numeric(18,0)  
  declare @mande numeric(18,0)
  declare @acctype int

  set @acctype=dbo.GetAccountingMethod()
  set @acctype=ISNULL(@acctype,0)

--    select  top 1 @Result =  credit from DriverCredit where driverCode=@driverCode

  if @acctype>=1 
  begin
	  select  @Bes=sum((isnull(MabSer,0)-isnull(MabSer,0))) ,@Bed=sum(floor(ROUND(((isnull(MabSer,0)* isnull(Per,0))/100),3))+isnull(MabDebit,0) ) 
	  from contacts  where Status=1 
	  and taxicode=@driverCode
	  and KhodroCode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)


	  select  @Bed=sum((isnull(MabSer,0)-isnull(MabSer,0))) ,@Bes=sum(floor(ROUND(dbo.GetDiscountService(mabser,PerDiscount,MaxDiscount),3)) ) 
	  from contacts  where Status=1 and isnull(PerDiscount,0)<>0
	  and taxicode=@driverCode
	  and KhodroCode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0) 

	  	  --  bedehkari abonman roozzane
	  select  @Bes=sum((isnull(SMablagh,0)-isnull(SMablagh,0))) ,@Bed=sum( isnull(SMablagh,0)) 
	 from SHsanadDay inner join SdsanadDay on(ShCode=ShId) where isnull(SMablagh,0)<>0 
	  and TaxiCode=@driverCode
	  and KhodroCode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)

	  select   @Bed=sum(isnull(mab,0)),@Bes=sum((isnull(mab,0) -isnull(mab,0) ))  
	  from CreditDebit  where mtype=1 and isnull(expired,0)=0
	  and CarCode=@driverCode 
	  and Khodcode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0) 
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)

	  select  @Bed=sum((isnull(mab,0) -isnull(mab,0))),@Bes=sum(isnull(mab,0))
	  from CreditDebit  where mtype=2  and isnull(expired,0)=0
	  and CarCode=@driverCode
	  and Khodcode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)

	  set @mande=@BedAll-@BesAll
	  set @mande=floor(@mande/10) 
  end
  else 
  begin

	  select  @Bed=sum((isnull(MabSer,0)-isnull(MabSer,0))) ,@Bes=sum(floor(ROUND(((isnull(MabSer,0)* isnull(PerDiscount,0))/100),3)) ) 
	  from contacts  where Status=1 and isnull(PerDiscount,0)<>0
	  and taxicode=@driverCode
	  and KhodroCode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)

	  select   @Bed=sum(isnull(Mablagh,0)),@Bes=sum((isnull(Mablagh,0) -isnull(Mablagh,0) ))  
	  from  Hsanad
	  left outer join Dsanad on (Dscode=Hscode)
	  left outer join Taxies on (TCode=DrvCode)
	   where Mablagh Is not null
	  and DrvCode=@driverCode 
	  --and Khodcode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0) 
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)



	  select  @Bed=sum((isnull(mab,0) -isnull(mab,0))),@Bes=sum(isnull(mab,0))
	  from Fishes  where TId=@driverCode
	--  and Khodcode= @carCode 

	  set @BedAll=isnull(@BedAll,0)+isnull(@Bed,0)
	  set @BesAll=isnull(@BesAll,0)+isnull(@Bes,0)

	  set @mande=@BedAll-@BesAll
	  set @mande=floor(@mande/10) 

 end
 
 if (@mande>0) 
 begin
  
   set @Result=' مانده بدهي شما '+dbo.AddSeperator(@mande)+' تومان '+' مي باشد '
 end
 else
 if (@mande<0) 
 begin
   set @Result=' مانده بستانکاري شما '+ dbo.AddSeperator(-@mande)+' تومان '+' مي باشد '
 end
 else
 if (@mande=0) 
 begin
   set @Result=' شما مانده حساب نداريد '
 end

   Return isnull(@Result,0)

END

