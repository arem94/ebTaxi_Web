Alter table [Eshterakat] add StCode2 int null
GO
Alter table eshterakat add birthdate char(10) null
GO
Alter table eshterakat add natCode date null
GO
Alter table eshterakat add firstName varchar(50) null
GO
Alter table eshterakat add lastName varchar(50) null
GO
ALTER TABLE Eshterakat ADD	gender tinyint null
GO
alter table eshterakat add defLat numeric(18,6) null
GO
alter table eshterakat add defLng numeric(18,6) null
GO
alter table eshterakat add password varchar(100) null
GO
alter table eshterakat add activeBusinessPanel tinyint null
