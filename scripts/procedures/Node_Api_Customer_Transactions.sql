Create proc [dbo].[Node_Api_Customer_Transactions]
    @userCode int,
    @startDate varchar(10)='',
    @endDate varchar(10)=''
AS
BEGIN

            select CrId as id
	, SaveDate as [date]
	, cast(savetime as varchar(5)) as [time]
	, (CASE WHEN isnull(Description,'')='' then ' برگه پرداخت '  else [Description] end) as  [description]
	, isnull(DebitPrice,0) as debit
	, (isnull(CreditPrice,0)-isnull(CreditPrice,0)) as credit
        from CreditDebitCustomer
        where (TrType=11 or TrType=12 )
            and isnull(Expired,0)<>1 and isnull(expired,0)=0
            and CustCode=@userCode
            and ( (@startDate='') or (SaveDate>=@startDate) )
            and ( (@endDate='') or (SaveDate<=@endDate) )

    union all

        select CrId as id
	, SaveDate as [date]
	, cast(savetime as varchar(5)) as [time]
	, (CASE WHEN isnull(Description,'')='' then ' برگه دریافت '  else [Description] end) as  [description]
	, isnull(DebitPrice,0)-isnull(DebitPrice,0) as debit
	, (isnull(CreditPrice,0)) as credit
        from CreditDebitCustomer
        where TrType in (1,2,3,4,5,6)
            and isnull(Expired,0)<>1 and isnull(expired,0)=0
            and CustCode=@userCode
            and ( (@startDate='') or (SaveDate>=@startDate) )
            and ( (@endDate='') or (SaveDate<=@endDate) )

    order by [date] desc,[time] desc


end     
 
