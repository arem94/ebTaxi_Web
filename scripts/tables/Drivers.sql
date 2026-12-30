alter table Drivers add companycode int null
go
CREATE INDEX IX_Drivers_companycode ON Drivers (companyCode asc);
go
ALTER TABLE [dbo].[Drivers] ADD  CONSTRAINT [DF_companycode_Drivers]  DEFAULT ((1)) FOR [companyCode]
GO
update Drivers set companycode=1 where companycode is null
go
Alter table [Drivers] add RFID Varchar(20) null
GO
Alter table drivers add isAutoAcceptEnable tinyint null
GO
Alter table drivers add isAutoAcceptAccess tinyint null
GO
Alter table drivers add isAutoAcceptForce tinyint null
GO

update drivers set natCode = ParNo  where isnull(natCode,'') = '' 
Go
--رانندگانی که خروج خورده و یا سرویسی دریافت نکرده اند
delete 
from drvCar 
where DrvCode in (
	select ParNo
	from drivers 
	where natCode in (
		SELECT natCode
		FROM Drivers
		GROUP BY natCode
		HAVING COUNT(*) > 1
	)
	or natCode is  null
)
and (toDate is not null
or not exists (select 1 from  Contacts where hoshCode = drvCode and status <> 6)
)

GO

--رانندگانی که در drvCar ثبت نشده است
delete
from drivers 
where (natCode in (
	SELECT natCode
	FROM Drivers
	GROUP BY natCode
	HAVING COUNT(*) > 1
)
or natCode is  null)
and (parNo not in (
	select drvCode
	from drvCar 
	where DrvCode in (
		select ParNo
		from drivers 
		where natCode in (
			SELECT natCode
			FROM Drivers
			GROUP BY natCode
			HAVING COUNT(*) > 1
		)
		or natCode is  null
	)
))

GO
CREATE UNIQUE  INDEX IX_Drivers_natCode ON Drivers (natCode desc);