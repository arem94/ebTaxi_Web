
Alter table CancelType add limitCount int null
go
Alter table CancelType add limitShow int null
go
Alter table CancelType add afterlimitShow int null
go
Alter table CancelType add [description] varchar(3000) null

go
Alter Table CancelType add back2turn tinyint null

go

Alter Table CancelType add minuteAbleView int null
go
Alter Table CancelType add wrongSt tinyint null
GO
alter table cancelType add maxTripDistance int null
GO
alter table cancelType add afterMin int null
GO
alter table CancelType add resetTripInRow tinyint null
GO
alter table CancelType add lockDuration int null
GO
Alter table CancelType add editTrip tinyint null
Go
alter table cancelType add activeFromTime time null
GO
alter table cancelType add activeToTime time null
GO
alter table cancelType add minTripDistance int null