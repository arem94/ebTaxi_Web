

CREATE INDEX IX_UserId ON Contacts (UserId desc) ;
GO
CREATE INDEX IX_UserChId ON Contacts (UserChId desc);
GO
CREATE INDEX IX_taxiCode ON Contacts (taxiCode desc);
GO
CREATE INDEX IX_StReg ON Contacts (StReg desc);
GO
CREATE INDEX IX_StCode ON Contacts (StCode desc);
GO
CREATE INDEX IX_Status ON Contacts (Status desc);
GO
CREATE INDEX IX_SendDate ON Contacts (SendDate desc);
GO
CREATE INDEX IX_SendTime ON Contacts (SendTime desc);
GO
CREATE INDEX IX_priority ON Contacts (priority desc);
GO
CREATE INDEX IX_moshCode ON Contacts (moshCode desc);
GO
CREATE INDEX IX_khodroCode ON Contacts (khodroCode desc);
GO
CREATE INDEX IX_haveLate ON Contacts (haveLate desc);
GO
CREATE INDEX IX_finished ON Contacts (finished desc);
GO
CREATE INDEX IX_eshCode ON Contacts (eshCode desc);
GO
CREATE INDEX IX_contTime ON Contacts (contTime desc);
GO
CREATE INDEX IX_contdatetime ON Contacts (contDate desc,contTime desc,priority desc);
GO
CREATE INDEX IX_contDate ON Contacts (contDate desc);
GO
CREATE INDEX IX_contacts ON Contacts (priority desc,contDate desc,contTime desc);
GO
CREATE INDEX IX_canceled ON Contacts (canceled desc);
GO
CREATE INDEX IX_MoshZone ON Moshtarek (MoshZone desc);
GO
CREATE INDEX IX_MoshZang ON Moshtarek (MoshZang desc);
GO
CREATE INDEX IX_MoshAddr ON Moshtarek (MoshAddr desc);
GO
CREATE INDEX IX_IsArc ON Moshtarek (IsArc desc);
GO
Alter table Moshtarek add isStCorrect tinyint null
GO
Alter table Moshtarek Add findStGeocoding int null
GO
Alter table Moshtarek Add findStAI int null
GO
Alter table Moshtarek add cityCode int null
