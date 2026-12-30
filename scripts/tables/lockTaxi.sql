alter table LockTaxi add smartCode bigint null
go
alter table LockTaxi add carCode bigint null

GO

CREATE INDEX IX_TLCode ON LockTaxi (TLCode desc);
GO
CREATE INDEX IX_SmartCode ON LockTaxi (smartCode desc);
