DECLARE @_fromTime AS DATETIME2 = isnull(@fromTime, getDate());

SELECT	t.tId AS tariffCode,
		t.addedBy,
		t.tariffName,
		isnull(t.tariffDesc, '') AS tariffDesc,
		isnull(t.tariffIconUrl, '') AS tariffIconUrl,
		isnull(t.stepCount, 0) AS stepCount,
		isnull(t.stepPrice, 0) AS stepPrice,
		isnull(t.isDefault, 0) AS isDefault,
		t.lineCode,
		t.classCode,
		CarClass.className,
		coname AS companyName,
		khName AS lineName,
		t.degree,
		t.fromSt,
		t.toSt,
		t.roundNumber,
		t.maxStopSpeed,
		t.useInCustomer,
		t.useInOperator,
		t.useInTaximeter,
		t.incomePrice,
		t.pricePerKm / 1000.000 AS pricePerMeter,
		t.pricePerKM,
		t.pricePerStoppingMin,
		t.pricePerTrafficMin,
		t.pricePerMovingMin,
		t.companyCode,
		t.startTime,
		t.endTime
FROM	tblTariff AS t
		LEFT OUTER JOIN
		CarClass
		ON classCode = classId
		LEFT OUTER JOIN
		Company
		ON companyCode = coId
		LEFT OUTER JOIN
		Khat
		ON lineCode = KhCode
WHERE	((([endTime] > GETDATE()
			OR [endTime] IS NULL)
			AND isnull(@isShowArchive, 0) = 0)
		OR isnull(@isShowArchive, 0) = 1)
		AND (isnull(@classCode, 0) = 0
			OR @classCode = t.classCode)
		AND (isnull(@lineCode, 0) = 0
			OR @lineCode = t.lineCode)
		AND (isnull(@degree, 0) = 0
			OR @degree = t.degree)
		AND (t.startTime IS NULL
			OR t.startTime <= @_fromTime)
		AND (t.archiveTime IS NULL
			OR t.archiveTime >= getDate());