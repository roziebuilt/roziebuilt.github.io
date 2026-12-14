# Time-off app: screens and Power Fx formulas

Sample by Rozie Built (roziebuilt.com). Made-up company: Cedar Ridge Supply Co.

**Data:** two SharePoint lists, `Time Off Requests` and `Time Off Balances` (columns in `list-columns.csv`). Connectors: SharePoint and Office 365 Users, both standard, so no premium license is needed. Index EmployeeEmail and ManagerEmail so the filters below stay under the delegation limit as the lists grow.

## App

**App.Formulas** (named formulas, recalculated when needed)
```
MyEmail = Lower(User().Email);
MyName = User().FullName;
MyManagerEmail = Lower(Office365Users.ManagerV2(User().Email).mail);
IsManager = !IsEmpty(Filter('Time Off Requests', ManagerEmail = MyEmail));
```

**App.StartScreen**
```
scrHome
```

## scrHome (balances and my requests)

**galBalances.Items**
```
Filter('Time Off Balances', EmployeeEmail = MyEmail)
```

**lblHours.Text** (inside galBalances)
```
ThisItem.HoursLeft & " h"
```

**galMyRequests.Items**
```
SortByColumns(
    Filter('Time Off Requests', EmployeeEmail = MyEmail),
    "StartDate", SortOrder.Descending
)
```

**lblStatus.Fill** (status pill)
```
Switch(ThisItem.Status.Value,
    "Approved", RGBA(231, 244, 236, 1),
    "Denied",   RGBA(251, 233, 236, 1),
    "Pending",  RGBA(232, 241, 251, 1),
    RGBA(241, 242, 244, 1))
```

**btnNewRequest.OnSelect**
```
Reset(ddType); Reset(dpStart); Reset(dpEnd); Reset(txtNote);
Navigate(scrRequest, ScreenTransition.Cover)
```

**btnApprovals.Visible**
```
IsManager
```

## scrRequest (new request)

**ddType.Items**
```
Choices('Time Off Requests'.RequestType)
```

**locWorkdays** (set on dpStart.OnChange and dpEnd.OnChange, also used by lblHours)
```
UpdateContext({
    locWorkdays: If(
        dpEnd.SelectedDate < dpStart.SelectedDate, 0,
        CountIf(
            ForAll(
                Sequence(DateDiff(dpStart.SelectedDate, dpEnd.SelectedDate, TimeUnit.Days) + 1),
                DateAdd(dpStart.SelectedDate, Value - 1, TimeUnit.Days)
            ),
            Weekday(Value, StartOfWeek.Monday) < 6
        )
    )
})
```

**lblHours.Text**
```
locWorkdays & " workdays · " & locWorkdays * 8 & " hours"
```

**locLeft** (hours left for the chosen type)
```
LookUp('Time Off Balances', EmployeeEmail = MyEmail && BalanceType.Value = ddType.Selected.Value, HoursLeft)
```

**lblError.Text** (blank when the request is valid)
```
If(
    IsBlank(dpStart.SelectedDate) || IsBlank(dpEnd.SelectedDate), "Pick a start and end date.",
    dpEnd.SelectedDate < dpStart.SelectedDate, "The end date is before the start date.",
    dpStart.SelectedDate < Today(), "The start date has passed.",
    locWorkdays = 0, "Those dates are all weekend days.",
    locWorkdays * 8 > LookUp('Time Off Balances', EmployeeEmail = MyEmail && BalanceType.Value = ddType.Selected.Value, HoursLeft),
        "That's more hours than you have left.",
    ""
)
```

**btnSubmit.DisplayMode**
```
If(IsBlank(lblError.Text), DisplayMode.Edit, DisplayMode.Disabled)
```

**btnSubmit.OnSelect**
```
Patch('Time Off Requests', Defaults('Time Off Requests'), {
    Title: ddType.Selected.Value & " " & Text(dpStart.SelectedDate, "mmm d") & " to " & Text(dpEnd.SelectedDate, "mmm d"),
    EmployeeName: MyName,
    EmployeeEmail: MyEmail,
    ManagerEmail: MyManagerEmail,
    RequestType: ddType.Selected,
    StartDate: dpStart.SelectedDate,
    EndDate: dpEnd.SelectedDate,
    Hours: locWorkdays * 8,
    Note: txtNote.Text,
    Status: {Value: "Pending"}
});
If(
    IsEmpty(Errors('Time Off Requests')),
    Notify("Request sent to your manager", NotificationType.Success); Navigate(scrHome, ScreenTransition.UnCover),
    Notify("Couldn't save: " & First(Errors('Time Off Requests')).Message, NotificationType.Error)
)
```

## scrApprovals (managers only)

**galPending.Items**
```
SortByColumns(
    Filter('Time Off Requests', ManagerEmail = MyEmail && Status.Value = "Pending"),
    "StartDate", SortOrder.Ascending
)
```

**btnApprove.OnSelect**
```
With({req: ThisItem, bal: LookUp('Time Off Balances', EmployeeEmail = ThisItem.EmployeeEmail && BalanceType.Value = ThisItem.RequestType.Value)},
    Patch('Time Off Requests', req, {Status: {Value: "Approved"}, DecidedBy: MyName, ManagerComment: txtComment.Text});
    Patch('Time Off Balances', bal, {HoursLeft: bal.HoursLeft - req.Hours})
);
Notify("Approved", NotificationType.Success)
```

**btnDeny.OnSelect**
```
Patch('Time Off Requests', ThisItem, {Status: {Value: "Denied"}, DecidedBy: MyName, ManagerComment: txtComment.Text});
Notify("Denied", NotificationType.Warning)
```

## scrWhosOut (team calendar)

**galOut.Items** (approved time off that overlaps the next 14 days)
```
SortByColumns(
    Filter('Time Off Requests',
        Status.Value = "Approved",
        StartDate <= DateAdd(Today(), 14, TimeUnit.Days),
        EndDate >= Today()),
    "StartDate", SortOrder.Ascending
)
```

## Optional additions

- A Power Automate flow on "When an item is created" in Time Off Requests that emails the manager or posts an approval in Teams.
- Holidays: a `Company Holidays` list, and in locWorkdays exclude dates found in it with `&& IsBlank(LookUp('Company Holidays', HolidayDate = Value))`.
- Yearly balance reset: a scheduled flow on Jan 1 that sets HoursLeft from each person's allowance.
