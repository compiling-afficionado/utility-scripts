# NOTE: Run in admin PS session
# Description: Printer troubleshooting script. Useful for diagnosing printer
# and print driver issues in Win systems caused by Win Updates etc.

# --- Info gathering ---
# Get installed printers
Get-Printer | ft Name, DriverName, PortName, PrinterStatus, WorkOffline, JobCount -AutoSize
# Get printer drivers
Get-PrinterDriver | ft Name, Manufacturer, DriverVersion -AutoSize
# Verify HW is enumerating
Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like "*<Model>*" } | ft Status, Class, FriendlyName, InstanceId -AutoSize # TODO: either allow user input or take info from step 1 and produce details for all installed printers
# Check printer ports
Get-PrinterPort | ft Name, Description -AutoSize
# Check spooler service
Get-Service Spooler | fl Status, StartType

# --- Resolution ---
# Remove printer by name
Remove-Printer -Name "<NAME>"
# Restart print spooler
Restart-Service Spooler -Force
# ! Restart machine here with printer on and connected 
# ! Re-check installed printers and ports here
# Re-add printer on correct port
Add-Printer -Name "<NAME>" -DriverName "<DRIVER>" -PortName "USB001"
# ! list printers again and verify addition was successful
# Send test printjob
Invoke-CimMethod -InputObject $(Get-CimInstance Win32_Printer -Filter "Name='<NAME>'") -MethodName PrintTestPage
