# lab 10 - the fleet report

pair:   driver first half: zhassar
machine: DESKTOP-UPCBOTF (windows 10 home)
date: 20.12.2026

## how to run

put the staff csv from canvas in the lab folder and name it `staff.csv`, then:

```powershell
cd labs/lab10-pipeline
pwsh ./scripts/Get-FleetReport.ps1
```

if the csv is somewhere else, give the path: `-StaffCsv <path>`. the script writes two
files to the `output` folder: `fleet-clean.csv` and `fleet-report.html`. it takes the
paths from the place where the script is, so it works from any folder, not only from
my folder. the output folder can be changed with `-OutDir`.

## what was wrong with the input

i looked at the file before i wrote any rule. the file has 25 data rows and 6 columns
(EmployeeId, FullName, Department, Email, Hostname, HireDate). lines end with CRLF,
Import-Csv is ok with that. problems i found:

- **exact duplicate:** E1007 is two times, same data.
- **near duplicate:** E1015 is two times, the second one has the name in lower case
  and a space at the end. i kept the first one.
- **department names:** 5 real departments but 12 different spellings, for example
  IT, it, I.T., Information Technology, or Finance, " finance ", FIN, or HR and
  Human Resources, or Sales and "sales ". plus 1 row with empty department.
- **empty required fields:** 1 row without EmployeeId, 1 without Department,
  1 without Hostname. one more Hostname is the placeholder CHANGE-ME.
- **dates:** 3 different formats in the 25 rows: yyyy-MM-dd (21 rows), dd.MM.yyyy
  (3 rows) and dd/MM/yyyy (1 row, 03/04/2023). also one date that does not exist:
  2023-02-30.
- **email:** one email with capital letters (A.Tulegenova@INNOTECH.KZ).

## how the rows were cleaned

- whitespace trimmed, names with double spaces fixed, emails to lower case.
- department names mapped to 5 names: IT, Finance, HR, Sales, Logistics.
- dates in yyyy-MM-dd and dd.MM.yyyy changed to yyyy-MM-dd.
- the date 03/04/2023 can be 3 april or 4 march, so i did not guess. i flagged it.
- the duplicates are removed and counted.
- rows i could not repair get Status = FLAGGED and a Problems text. they are not
  dropped.

numbers: 25 rows read, 2 duplicates removed, 23 rows kept, 17 ok, **6 flagged**.

| EmployeeId | why flagged |
|---|---|
| E1001 | Hostname is CHANGE-ME |
| E1011 | ambiguous date 03/04/2023 |
| E1014 | Hostname empty |
| (empty) | EmployeeId missing (Arman Dzhaksybekov) |
| E1017 | Department empty |
| E1018 | date 2023-02-30 does not exist |

## join, filter, sort, group

- live data from the machine: hostname, os version, memory, free disk, uptime,
  logged on user. it is on the top of the html report.
- join: by Hostname. the row where the hostname is the same as this machine gets the
  live columns. other rows stay empty, because i can only read live data from the
  machine where the script runs.
- sort: by Department and then by FullName.
- filter and group: the html has one table for every department with the ok rows.
  the flagged rows are in a separate table "needs attention" at the end.
- the csv has all 23 kept rows with the Status column.

## what did not work the first time

first, powershell did not start the script. it showed an error that the file is not
digitally signed. it was the execution policy, because the zip came from the internet.
i allowed scripts only for the current window with
`Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` and then it started.

second, the first run gave a warning that the parameter `-NoTypeInformation` is
obsolete in powershell 7. nothing was broken and the csv was ok, but i removed the
parameter from the script, because pwsh 7 does not write type information by default.

## output

- `output/fleet-clean.csv`
- `output/fleet-report.html`
