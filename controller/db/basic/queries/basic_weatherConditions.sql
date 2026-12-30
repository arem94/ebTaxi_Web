	 select 
        fromStCode,
        toStCode,
        companyCode,
        grade,
        [desc],
	    case when grade = 2 then (select isnull(redStatusPercent,0) from Savabet) else	 (select isnull(orangeStatusPercent,0) from Savabet) end as [percent]
	 from tblWeatherConditions where
	 startTime < getDate() and
	 (archiveTime is null or archiveTime > getDate()) 
     