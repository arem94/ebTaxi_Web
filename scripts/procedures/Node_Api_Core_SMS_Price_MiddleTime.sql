Create proc [dbo].[Node_Api_Core_SMS_Price_MiddleTime]
as
begin


	CREATE TABLE #tmpInsertedSms (tripCode INT);


	;WITH SMS_CTE AS (
		select top 100 
			concat('کرایه سفر با مبدا و مقصد اعلامی ' ,isnull(dbo.AddSeperator(concat(cast(Mabdef*dbo.GetCurrencyExchangeRate() as numeric(18,0)),'')),''),dbo.GetCurrencyUnit()) as smsText,mobile,contid as tripCode,
			dateAdd(SECOND,totalDuration/3,arrivedTime) as smsPriceTime
			from  contacts
			left outer join Moshtarek on moshCOde= moshId
			where totalDuration > 0
			and priceSms is null
			and status = 1
			and isnull(finished,0) = 0
			--and contDate > '1405/01/04'
			and mobile is not null
			and Mabdef is not null
			order by contid desc
	)


	INSERT INTO tblSms(receiver, msgText,tripCode)
	OUTPUT inserted.tripCode INTO #tmpInsertedSms(tripCode)
	SELECT mobile, smsText,tripCode
	FROM SMS_CTE S
	WHERE smsPriceTime < getdate();

	-- حالا برو Contacts رو آپدیت کن
	UPDATE C
	SET priceSms = dbo.Node_2Time(getDate())
	FROM contacts C
	JOIN #tmpInsertedSms T ON C.contId = T.tripCode;

	DROP TABLE #tmpInsertedSms;

end