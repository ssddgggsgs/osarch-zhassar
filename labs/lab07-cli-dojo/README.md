# lab 7 - cli dojo

## what i did

i used cmd in my windows virtual machine and completed 15 out of 20 challenges.

## result

time is estimated from screenshot clocks, using the first screenshot at 19:09 as the reference (hh:mm). the exact timer start is unknown. elapsed times are in hh:mm.

| # | challenge | command | time |
|---|---|---|---|
| 1 | current directory | `cd` | 00:00 |
| 2 | computer and username | `hostname & whoami` | 00:02 |
| 3 | create directories | `mkdir C:\dojo\logs\old C:\dojo\backup` | 00:05 |
| 4 | create notes with time | `(echo dojo started& echo %time%) > C:\dojo\notes.txt` | 00:06 |
| 5 | find ping location | `where ping` | 00:07 |
| 6 | network information | `ipconfig /all \| findstr /i /c:"IPv4" /c:"Default Gateway" /c:"DNS Servers"` | 00:07 |
| 7 | save and count processes | `tasklist > C:\dojo\procs.txt` and `find /c /v "" C:\dojo\procs.txt` | 00:09 |
| 8 | stop notepad by pid | `start notepad`, `tasklist /fi "imagename eq notepad.exe"`, `taskkill /f /pid 4548` | 00:15 |
| 9 | find error lines | `findstr /b "ERROR" C:\dojo\logs\app.log` | 00:18 |
| 10 | count non-info lines | `find /v /c "INFO" < C:\dojo\logs\app.log` | 00:19 |
| 11 | copy and compare files | `copy C:\dojo\logs\app.log C:\dojo\backup\` and `dir C:\dojo\logs\app.log C:\dojo\backup\app.log` | 00:19 |
| 12 | save error message | `dir C:\nothing-here >nul 2>C:\dojo\errors.txt` | 00:22 |
| 13 | check gateway | `ping -n 1 192.168.18.2 >nul 2>&1 && echo gateway OK \|\| echo gateway DOWN` | 00:24 |
| 14 | find user1 | `findstr /i /n "user1" C:\dojo\logs\app.log` | 00:28 |
| 15 | sort scores | `sort /r C:\dojo\scores.txt` | 00:29 |

i found 7 error lines and 11 lines without info. both copies of app.log had the same size of 1071 bytes.

in challenge 14, user1 matches several log entries and also names like user10 and user11.

## what did not work the first time

taskkill did not work without the /f option. i added /f and stopped the process. i repeated challenge 8 later to save evidence, using pid 4180.

i also used the wrong gateway address when saving evidence. i checked ipconfig and corrected the command.

## evidence

- [command output](evidence/output-all-challenges.txt)
- [screenshots](evidence/screenshots/)
