
alter table StRegisterTemp add companyCode int null
go

alter table StRegisterTemp add lineCode int null
go


alter table StRegisterTemp add smartCode int null
go


alter table StRegisterTemp add tripCode int null
go


alter table StRegisterTemp add carCode int null
go





CREATE INDEX IX_StRegisterTemp_companyCode ON StRegisterTemp (companyCode asc);

go


CREATE INDEX IX_StRegisterTemp_lineCode ON StRegisterTemp (lineCode desc);

go


CREATE INDEX IX_StRegisterTemp_tripCode ON StRegisterTemp (tripCode desc);

GO
CREATE INDEX IX_StRegisterTemp_StrOutDate ON StRegisterTemp (StrOutDate ASC);


go
Alter table StRegisterTemp add reasonTurn smallInt null
Go
Alter table StRegisterTemp add opChangeTurn int null

GO
alter table stRegisterTemp add reqTime char(8) null
GO
alter table stRegisterTemp add regTime datetime2(7) null
