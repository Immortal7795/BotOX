@echo off
set subfolder=cavebot_configs
set source=H:\Scripting\OxygenOT\Scripts\Copy Paste\%subfolder%
set targetBase=C:\Users\Nyuky\AppData\Roaming\OxygenOT\OxygenOT IX\bot

for %%F in (Eternal Despair Tsukuyomi Immortal) do (
  echo Syncing %%F...
  robocopy "%source%" "%targetBase%\%%F\%subfolder%" /MIR /MT:8 /R:2 /W:3 /NFL /NDL
)

echo Done!