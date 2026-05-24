@echo off
set subfolder=Custom
set source=C:\Users\Nyuky\Desktop\OxygenOT\Scripts\Copy Paste\%subfolder%
set targetBase=C:\Users\Nyuky\AppData\Roaming\OxygenOT\OxygenOT IX\bot

for %%F in (Eternal Hikari Tsukuyomi Immortal) do (
  echo Syncing %%F...
  robocopy "%source%" "%targetBase%\%%F\%subfolder%" /MIR /MT:8 /R:2 /W:3 /NFL /NDL
)

echo Done!