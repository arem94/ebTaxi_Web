alter table [dbo].[Lastlatlon] add serviceCode int null
GO
alter table lastLatLon add carCode int null
go
alter table lastLatLon add smartCode int null
GO

alter table lastLatLonBefore add carCode int null
go
alter table lastLatLonBefore add smartCode int null

go
alter table lastLatLon add latOrginal numeric(18,6) null
go
alter table lastLatLon add lngOrginal numeric(18,6) null

go
alter table lastLatLon add latFake numeric(18,6) null
go
alter table lastLatLon add lngFake numeric(18,6) null
go
alter table lastLatLon add latOrginal numeric(18,6) null
go
alter table lastLatLon add lngOrginal numeric(18,6) null

go
alter table lastLatLon add latFake numeric(18,6) null
go
alter table lastLatLon add lngFake numeric(18,6) null


go
alter table lastLatLonBefore add latOrginal numeric(18,6) null
go
alter table lastLatLonBefore add lngOrginal numeric(18,6) null

go
alter table lastLatLonBefore add latFake numeric(18,6) null
go
alter table lastLatLonBefore add lngFake numeric(18,6) null
GO
Alter table lastlatlon add MCC int null
GO			
Alter table lastlatlon add MNC int null
GO			
Alter table lastlatlon add TAC int null
GO			
Alter table lastlatlon add CellID BigInt null