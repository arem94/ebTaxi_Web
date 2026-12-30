exec sp_rename 'CarClass.calssId' , 'classId' , 'COLUMN'
go 


Alter table carClass add category int null


go
Alter table carClass add moreLoadOption  bit null
go			 
Alter table carClass add morePeopleOption  bit null
go			 
Alter table carClass add disposalOption  bit null
go			 
Alter table carClass add coolerOption  bit null
go			 
Alter table carClass add driverSexOption bit null
go			 
Alter table carClass add escortOption  bit null
go			 
Alter table carClass add reserveOption  bit null
go			 
Alter table carClass add backToOriginOption bit null
go			 
Alter table carClass add descOption  bit null
go			 
Alter table carClass add maxDestCount  int null
go			 
Alter table carClass add resMinStep int null
go			 
Alter table carClass add reserveFrom char(8) null
go			 
Alter table carClass add reserveTo char(8) null
go			 
Alter table carClass add latestReservationTime int null
go			 
Alter table carClass add stopOption bit null
go
alter table CarClass add justReserve tinyint null

go
alter table CarClass add isActive tinyint null

go
alter table CarClass add classDesc Varchar(100) null

go
alter table CarClass add classImage Varchar(500) null
GO
alter table CarClass add  tripReasonOption bit null
GO
alter table CarClass add  tripReasonForce bit null
GO
Alter table CarClass add isDefault tinyint null