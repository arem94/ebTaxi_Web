DECLARE @fromDateStr AS CHAR (10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE, DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()), @fromDate)));

DECLARE @fromTimeStr AS CHAR (8) = dbo.Node_2Time((DATEADD(MINUTE, DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()), @fromDate)));

DECLARE @toDateStr AS CHAR (10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE, DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()), @toDate)));

DECLARE @toTimeStr AS CHAR (8) = dbo.Node_2Time((DATEADD(MINUTE, DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()), @toDate)));

SELECT		ContId AS tripCode,
			case 
			when [status]=0 then 'اعزام نشده'  
			when [status]=1 and [Finished] = 1 then 'اتمام شده'
			when [status]=1 then 'اعزام شده' 
			when [status]=6 then 'كنسل شده'  
			else dbo.getStrStatus([status])  end as statusStr,
			[status],
			dbo.Node_2DateTime(ISNULL(ContDate, 0), ISNULL(ContTime, 0)) AS callDate,
			dbo.Node_2DateTime(ISNULL(contacts.SendDate, 0), ISNULL(contacts.SendTime, 0)) AS sendDate,
			contacts.sendTime,
			ISNULL(CarType.Tname, '') AS carType,
			ISNULL(Khodro.Color, '') AS carColor,
			ISNULL(contacts.taxicode, 0) AS driverCode,
			ISNULL(MobCar, 0) AS drvMobile,
			isnull(custCode, 0) AS custCode,
			isnull(MoshName, 0) AS custName,
			STUFF(isnull(Moshtel, 0), 6, 4, '****') AS custMobile,
			-- isnull(Moshtel,0) custTel,
			'مالک' as ownerTypeStr,
			Moshtarek.MoshAddr AS originAddr,
			Contacts.stCode AS originSt,
			isnull(maghsad, 0) AS d1Address,
			Contacts.stcode2 AS d1StCode,
			isnull(maghsad2, 0) AS d2Address,
			isnull(stcode2, 0) AS d2StCode,
			concat(dbo.AddSeperator(isnull(MabSer, 0) * dbo.getCurrencyExchangeRate()), ' ', dbo.GetCurrencyUnit()) AS finalPriceStr,
			concat(dbo.AddSeperator(isnull(Mabdef, 0) * dbo.getCurrencyExchangeRate()), ' ', dbo.GetCurrencyUnit()) AS tripPriceStr,
			isnull(Ph, 0) AS ph,
			isnull(P2, 0) AS p2,
			isnull(P3, 0) AS p3,
			isnull(Piran, 0) AS pIran,
			isnull(Drivers.Name, '') AS drvName,
			isnull(Drivers.Family, '') AS drvFamily,
			isnull(stopTime, 0) AS stopTime,
			CONCAT(p2, ph, p3, '-', Piran) AS plaque,
			-- tblTripPath.distance as distance,
			-- tblTripPath.duration as duration,
			dbo.Node_GetTripPriceDiscountDesc(contid) AS priceDesc,
			Drivers.natCode
FROM		Contacts
			LEFT OUTER JOIN
			Moshtarek
			ON (MoshID = MoshCode)
			LEFT OUTER JOIN
			manageTaxi.dbo.Users AS a
			ON (a.User01 = Contacts.UserId)
			LEFT OUTER JOIN
			manageTaxi.dbo.Users AS b
			ON (b.User01 = Contacts.UserchId)
			LEFT OUTER JOIN
			khodro
			ON (id = KhodroCode)
			LEFT OUTER JOIN
			DrvCar
			ON (Carcode = Id
				AND drvcode = hoshCode
				AND DrvCar.toDate IS NULL)
			LEFT OUTER JOIN
			CarKhat
			ON (CarId = Id
				AND CarKhat.toDate IS NULL)
			LEFT OUTER JOIN
			Drivers
			ON (ParNo = hoshCode)
			LEFT OUTER JOIN
			CarType
			ON (CarType.TCode = Khodro.CType)
			LEFT OUTER JOIN
			CancelType
			ON (Contacts.cancelTypeDrv = cancelType.id)
			LEFT OUTER JOIN
			tblTripAlarmLogs
			ON contId = tripCode
			AND ([policy] = '1'
					OR [policy] = '2')
			AND taxicode LIKE sendTo
			LEFT OUTER JOIN
			tblPassengerTripCount
			ON MoshTel = callerId
			LEFT OUTER JOIN
			StRegister
			ON (Contacts.contid = StRegister.tripCode)
			LEFT OUTER JOIN
			(SELECT		TOP 1 *
			FROM			tblTripPath
			ORDER BY		id DESC) AS tblTripPath
			ON (tblTripPath.tripCode = contid)
WHERE		ContId IS NOT NULL
			AND (status = 0
				OR status = 1
				OR status = 3
				OR status = 4
				OR status = 6
				OR status = 7
				OR status = 8
				OR status = 9
				OR status = 10
				OR status = 11
				OR status = 12
				OR status = 13)
			AND ((isnull(@custCode, 0) = 0)
				OR (Contacts.EshCode = @custCode))
			AND ((isnull(@mobile, '') = '')
				OR (MoshTel = @mobile)
				OR (MoshZone = @mobile))
			AND (isnull(@custName, '') = ''
				OR (MoshName LIKE '%' + @custName + '%')
				OR (MoshAddr LIKE '%' + @custName + '%')
				OR (maghsad LIKE '%' + @custName + '%')
				OR (maghsad2 LIKE '%' + @custName + '%')
				OR (Dest LIKE '%' + @custName + '%')
				OR (SharhSabet LIKE '%' + @custName + '%')
				OR (Contacts.sharh LIKE '%' + @custName + '%')
				OR (cancelType.[type] LIKE '%' + @custName + '%')
				OR (a.user04 LIKE '%' + @custName + '%')
				OR (accessibilityStr LIKE '%' + @custName + '%'))
			AND (@toDate IS NULL
				OR (concat(@toDateStr, ' ', @toTimeStr) >= concat(contDate, ' ', contTime)))
			AND (@fromDate IS NULL
				OR (concat(@fromDateStr, ' ', @fromTimeStr) <= concat(contDate, ' ', contTime)))
			AND ((isnull(@oStCode, 0) = 0)
				OR (Contacts.StCode = @oStCode))
			AND ((isnull(@driverCode, 0) = 0)
				OR (Contacts.taxicode = @driverCode))
			AND ((isnull(@smartCode, 0) = 0)
				OR (drivers.ParNo = @smartCode))
			AND ((isnull(@tripCode, 0) = 0)
				OR (Contacts.contId = @tripCode))
			AND (isnull(@p2, '') = ''
				OR Khodro.P2 = @p2)
			AND (isnull(@p3, '') = ''
				OR Khodro.P3 = @p3)
			AND (isnull(@ph, '') = ''
				OR Khodro.Ph = @ph)
ORDER BY	ContId DESC
OFFSET @Offset * @pageSize ROWS FETCH NEXT @pageSize ROWS ONLY;