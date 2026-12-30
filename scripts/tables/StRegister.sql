
alter table StRegister add companyCode int null
go

alter table StRegister add lineCode int null
go


alter table StRegister add smartCode int null
go


alter table StRegister add carCode int null
go



alter table StRegister add tripCode int null
go


CREATE INDEX IX_StRegister_companyCode ON StRegister (companyCode asc);

go


CREATE INDEX IX_StRegister_lineCode ON StRegister (lineCode desc);

go


CREATE INDEX IX_StRegister_tripCode ON StRegister (tripCode desc);

go
Alter table StRegister add reasonTurn smallInt null
Go
Alter table StRegister add opChangeTurn int null

GO
alter table stRegister add reqTime char(8) null

GO
alter table stRegister add regTime datetime2(7) null
