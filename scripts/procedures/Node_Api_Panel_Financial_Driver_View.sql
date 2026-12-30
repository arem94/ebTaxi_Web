Create proc [dbo].[Node_Api_Panel_Financial_Driver_View]
@userCode int,
@addedBy int, -- userinsert
@creditDebitType int=1 ,  -- 1= debit   2 credit
@driverCode int=0,
@carCode int=0,  -- khodrocode
@startDate datetime2(7)= null,
@endDate  datetime2(7)= null,
@desc varchar(500) = null,
@fromAmount numeric(18,0) = null,
@toAmount numeric(18,0) = null,
@docNo varchar(100) = null,
@offset int = 0

as
begin

SELECT [mId] 
      ,[fishNo] as docNo
      ,[Mtype]  as docType
      ,[CreditDebit].[carCode]  as driverCode
      ,dbo.Node_2DateTime([SabtDate],[sabttime]) as saveDate
      ,dbo.Node_2DateTime([EditDate],[EditTime]) as editDate
      ,[Mab] as amount
      ,[UserId] as userCode 
      ,dbo.Node_2DateTime([VarizDate],'00:00:00') as transactionDate
      ,[userEdit]
	    ,[name] +[family] as driverName
      ,[Sharh] as [desc]
      ,[Khodcode] as carCode
      ,[Plak] as plaqueStr
      ,[serviceCode] as tripCode
	  ,COUNT(*) OVER () AS totalCount
	  ,sum(mab) Over () as sumAmount
  FROM [dbo].[CreditDebit]

  left outer join Drivers on parNo = dbo.Node_CarCode2SmartCode(Khodcode)
  where [Mtype] =@creditDebitType
  and ((isnull(@driverCode,0)=0)or([CreditDebit].CarCode=@driverCode))
  and ((isnull(@carCode,0)=0)or(Khodcode=@carCode))
  and ((isnull(@startDate,'')='')or(SabtDate>=dbo.Node_2ShamsiDate( @startDate)))
  and ((isnull(@endDate,'')='')or(SabtDate<= dbo.Node_2ShamsiDate(@endDate)))
  and ((isnull(@addedBy,0)=0)or([CreditDebit].UserId=@addedBy))
  and ((isnull(@desc,'')='')or(Sharh like '%'+@desc+'%'))
  and ((isnull(@fromAmount,0)=0)or([CreditDebit].Mab>=@fromAmount))
  and ((isnull(@toAmount,0)=0)or([CreditDebit].Mab<=@toAmount))
  and ((isnull(@docNo,'')='')or(FishNo=@docNo))

  order by [mId] desc OFFSET isnull(@Offset,0) ROWS FETCH NEXT 20 ROWS ONLY

end

