# Real-Time Wages

This context defines the money and time-tracking language for a local macOS menu bar utility that helps the user see real-time salary accrual and optionally track separate part-time work hours.

## Language

**Real-Time Earnings**:
The amount of salary accrued by the configured income profile at the current moment. It belongs to the salary calculation line and is not changed by part-time time tracking.
_Avoid_: salary timer, work-hour earnings

**Part-Time Work Time**:
Manually tracked time spent on separate hourly work. It is recorded independently from real-time salary accrual and does not affect wage calculations.
_Avoid_: salary work time, income schedule, work schedule

**Part-Time Earnings**:
The estimated money earned from part-time work time using an optional hourly rate. It belongs to the part-time tracking line and does not change real-time earnings.
_Avoid_: real-time earnings, salary earnings

**Part-Time Rate Currency**:
The currency used for the optional part-time hourly rate. It is independent from the salary and display currency settings unless the user chooses the same currency.
_Avoid_: salary currency, exchange-rate currency

**Automatic Stop**:
An app-created end to active part-time work time when the Mac locks, sleeps, shuts down, or the app exits. It exists to prevent non-work time from being counted as part-time work.
_Avoid_: pause, reset, salary stop

**Clear Part-Time Records**:
A confirmed manual user action that removes all recorded part-time work time when the part-time timer is not running. It is separate from stopping the current timer and is not performed automatically.
_Avoid_: stop, pause, reset earnings

**Menu Bar Amount**:
The money value shown in the macOS menu bar. It remains the primary status item and may visually indicate whether part-time work time is currently being tracked.
_Avoid_: timer icon, status icon

**Running Tint**:
The user-selectable color applied to the menu bar amount while part-time work time is being tracked. It indicates the part-time timer state, not a change in salary calculation.
_Avoid_: theme color, salary color
