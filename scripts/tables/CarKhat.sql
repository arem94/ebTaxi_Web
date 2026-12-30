alter table CarKhat add codeInLine int null

go

Alter table CarKhat add autoAcceptTrip tinyint null

GO
CREATE INDEX IX_CarKhat_CarId ON CarKhat (CarId ASC);

GO
CREATE INDEX IX_CarKhat_ToDate ON CarKhat (ToDate ASC);

go