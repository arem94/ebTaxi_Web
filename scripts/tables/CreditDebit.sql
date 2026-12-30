alter table creditDebit alter column FishNo Varchar(100)
go
CREATE INDEX IX_FishNo ON [CreditDebit] ([FishNo] desc);
GO
CREATE INDEX IX_CarCode ON [CreditDebit] ([CarCode] desc);
GO
CREATE INDEX IX_MType ON [CreditDebit] ([Mtype] desc);
Go
CREATE INDEX IX_SabtDate ON [CreditDebit] ([SabtDate] desc);
