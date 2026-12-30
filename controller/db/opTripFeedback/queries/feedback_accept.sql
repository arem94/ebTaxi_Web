INSERT  INTO tblTripFeedbackActor (
    feedbackCode,
    opCode,
    acceptTime
)
VALUES (@feedbackCode, @opCode, getDate());

update tblTripFeedback set [status] = 1 where id = 1

select  cast(1 as bit) as status,'با موفقیت انتخاب گردید' as [message]