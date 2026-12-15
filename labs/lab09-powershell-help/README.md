# Lab 9 — The help-system scavenger hunt

## Environment

- OS: Windows 10 (build 10.0.19045.6466)
- Shell: PowerShell 7.7.1
- Working directory shown in the transcript: `C:\Windows\System32`

## Preparation

I checked the installed PowerShell version with:

```powershell
$PSVersionTable.PSVersion
```

Result: Major `7`, Minor `7`, Patch `1`.

I ran `Update-Help` first, as required. It did **not** complete cleanly: PowerShell reported a `HelpInfoUri` problem for `Microsoft.PowerShell.PSResourceGet` / `PowerShellGet` and a 404 response for `PSReadLine`. The message suggested trying `Update-Help -UICulture en-US`. I did not treat this as a successful update. The local help topics used below were nevertheless available through `Get-Help`.

## Questions, answers, and help paths

> Note: the class handout containing the exact wording of the fifteen questions was not part of the lab PDF or the text transcripts available for this write-up. The headings below reconstruct the fifteen topics from the PowerShell help work and command output recorded during the session. If the instructor's wording differs, retain the answers and replace the headings with the exact handout wording.

### 1. What does `-Force` do for `Stop-Service`?

**Answer:** `-Force` forces a service to stop even when it has dependent services. `-WhatIf` only displays what would happen and does not execute the stop operation.

**Help path:**

```powershell
Get-Help Stop-Service -Full
```

### 2. How can commands related to processes be found?

**Answer:** Search by noun with `Get-Command -Noun Process`. The session returned `Debug-Process`, `Get-Process`, `Start-Process`, `Stop-Process`, and `Wait-Process`.

**Help / discovery path:**

```powershell
Get-Command -Noun Process
```

### 3. How can `Get-ChildItem` search subdirectories, and how can recursion be limited?

**Answer:** `-Recurse` includes items in child directories. `-Depth` limits how many directory levels are included. For example, `-Depth 2` includes the starting directory and the first two subdirectory levels.

**Help path:**

```powershell
Get-Help Get-ChildItem -Full
Get-Help Get-ChildItem -Parameter Recurse
Get-Help Get-ChildItem -Parameter Depth
```

### 4. How are hidden items handled by `Get-ChildItem`?

**Answer:** `-Hidden` selects hidden items (FileSystem provider only). Hidden items are not displayed by default; `-Force` can be used to include hidden items.

**Help path:**

```powershell
Get-Help Get-ChildItem -Parameter Hidden
```

### 5. What is an alias, and how can aliases be inspected?

**Answer:** An alias is an alternate name for a cmdlet or command. `Get-Alias` lists aliases in the current session. Examples include `%` for `ForEach-Object`, `?` for `Where-Object`, and `sort` for `Sort-Object`.

**Help / discovery path:**

```powershell
Get-Help Get-Alias -Full
Get-Help about_Aliases
Get-Alias sort
```

### 6. How can the last lines of a file be displayed?

**Answer:** Use `Get-Content` with `-Tail` to retrieve a specified number of lines from the end of a file. The parameter also has the alias `-Last`.

**Help path:**

```powershell
Get-Help Get-Content -Parameter Tail
```

### 7. What comparison operators are available, and are string comparisons case-sensitive?

**Answer:** PowerShell includes equality (`-eq`, `-ne`), ordering (`-gt`, `-ge`, `-lt`, `-le`), matching (`-like`, `-match`), containment, type, and replacement operators. String comparisons are case-insensitive by default. Adding `c` makes an operator case-sensitive; for example, `-ceq` is the case-sensitive form of `-eq`.

**Help path:**

```powershell
Get-Help about_Comparison_Operators
```

### 8. What object/property information can be inspected for a process?

**Answer:** `Get-Process` returns process objects. `Get-Member` can inspect their members. In the recorded check, `WorkingSet64` was a property of `System.Diagnostics.Process` and its type was `long`.

**Help / inspection path:**

```powershell
Get-Help Get-Process -Full
Get-Process | Get-Member -Name WorkingSet64
```

### 9. How can the five processes with the highest CPU values be displayed?

**Answer:** Sort process objects by `CPU` in descending order and select the first five. The session used:

```powershell
Get-Process | Sort-Object CPU -Descending | Select-Object -First 5 Name, CPU
```

**Help / command path:**

```powershell
Get-Help Get-Process -Full
Get-Help Sort-Object -Full
Get-Help Select-Object -Full
```

### 10. How can a remote TCP port be tested?

**Answer:** `Test-NetConnection` provides network diagnostic information. Its `-Port` parameter tests TCP connectivity to the specified remote computer and port.

**Help path:**

```powershell
Get-Help Test-NetConnection -Full
```

### 11. What does the `Delimiter` parameter do in `Import-Csv`?

**Answer:** It specifies the character that separates property values in the CSV input. The default delimiter is a comma. For a semicolon-separated file, specify the semicolon as a quoted character, for example `-Delimiter ';'`.

**Help path:**

```powershell
Get-Help Import-Csv -Parameter Delimiter
```

### 12. How can execution policies be inspected, and what is their purpose?

**Answer:** `Get-ExecutionPolicy -List` displays policy values at each scope. The recorded result was `Undefined` for `MachinePolicy`, `UserPolicy`, `Process`, and `CurrentUser`, and `RemoteSigned` for `LocalMachine`. Execution policy controls the conditions under which PowerShell loads configuration files and runs scripts; it is a safety feature, not a security boundary.

**Help / verification path:**

```powershell
Get-Help Get-ExecutionPolicy -Full
Get-Help about_Execution_Policies
Get-ExecutionPolicy -List
```

### 13. How can the System event log be queried with a limit on the number of returned events?

**Answer:** The relevant cmdlet is `Get-WinEvent`; its `-LogName` parameter selects a log and `-MaxEvents` limits the number of returned events. A typical query is `Get-WinEvent -LogName System -MaxEvents 20`.

**Help path to verify the parameters:**

```powershell
Get-Help Get-WinEvent -Full
Get-Help Get-WinEvent -Parameter LogName
Get-Help Get-WinEvent -Parameter MaxEvents
```

### 14. What type of object does `Get-Date` return, and how can a date be shifted by 30 days?

**Answer:** `(Get-Date).GetType().FullName` returned `System.DateTime`. The `AddDays()` method can create a date 30 days later:

```powershell
(Get-Date).AddDays(30)
```

**Inspection path:**

```powershell
Get-Help Get-Date -Full
(Get-Date).GetType().FullName
(Get-Date).AddDays(30)
```

### 15. What is the purpose of `-WhatIf`?

**Answer:** `-WhatIf` previews the action a command would take without actually performing that action. It is useful for checking the effect of a command before running it.

**Help path:**

```powershell
Get-Help about_CommonParameters
Get-Help Stop-Service -Full
```

## CMD comparison (three equivalents)

The three CMD help commands were run in `cmd.exe` on Windows 10. Their full captured help output is in [`evidence/cmd-equivalents.txt`](evidence/cmd-equivalents.txt).

| CMD help command | Purpose shown by CMD help | Closest PowerShell command |
|---|---|---|
| `dir /?` | Lists files and subdirectories; supports switches such as `/S` and `/A`. | `Get-ChildItem` |
| `type /?` | Displays the contents of a text file. | `Get-Content` |
| `find /?` | Searches for a text string in one or more files; supports options such as `/I`, `/N`, and `/C`. | `Select-String` |

## Conclusion

For this task, CMD was quicker to approach for a single command because typing `/?` immediately displayed a compact syntax summary and its switches. PowerShell's help system took more navigation: I used `Get-Help` with `-Full`, `-Parameter`, and `about_` topics to move from a cmdlet to a particular parameter or concept. However, PowerShell's help was more descriptive and connected naturally to its object pipeline—for example, help for `Get-Process` could be followed by `Get-Member` to inspect the returned object's properties. The failed `Update-Help` attempts were also a practical obstacle: some modules reported a URL/404 error even though the local help topics used in the lab remained accessible.
