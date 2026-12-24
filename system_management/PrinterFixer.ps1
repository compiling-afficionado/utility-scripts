# NOTE: Run in admin PS session
# Description: Printer troubleshooting script. Useful for diagnosing printer
# and print driver issues in Win systems caused by Win Updates etc.

# --- Info gathering ---
# Get installed printers
Write-Output " --- INSTALLED PRINTERS ---"
Get-Printer | ft Name, DriverName, PortName, PrinterStatus, WorkOffline, JobCount -AutoSize
# Get printer drivers
Write-Output " --- INSTALLED DRIVERS ---"
Get-PrinterDriver | ft Name, Manufacturer, DriverVersion -AutoSize
# Check printer ports
Write-Output " --- ASSIGNED PRINTER PORTS ---"
Get-PrinterPort | ft Name, Description -AutoSize
# Check spooler service
Write-Output " --- SPOOLER SERVICE STATUS ---"
Get-Service Spooler | fl Status, StartType
# Verify HW is enumerating
Write-Output " --- VERIFY HW ENUM ---"
Write-Output "Please input if you want to provide printer glob (without * chars) [m]anually or enumerate [a]ll printers found:"
$key = $Host.UI.RawUI.ReadKey()
if ($key.Character -eq 'm') {
  $printerGlob = Read-Host -Prompt "Please input name or partial printer name glob (without wrapper * chars): "
  Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like "*$printerGlob*" } | ft Status, Class, FriendlyName, InstanceId -AutoSize
}
elseif ($key.Character -eq 'a') {
  Write-Output "Enum for all installed printers:" 
  foreach ($printer in $(Get-Printer)) {
    Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like "*$printer.Name*" } | ft Status, Class, FriendlyName, InstanceId -AutoSize
  }
}
else {
  Write-Output "No valid option selected, skipping."
}
#Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -like "*<Model>*" } | ft Status, Class, FriendlyName, InstanceId -AutoSize
# TODO: either allow user input or take info from step 1 and produce details for all installed printers


# --- Resolution ---
# Remove printer by name
#Remove-Printer -Name "<NAME>"
# Restart print spooler
#Restart-Service Spooler -Force
# ! Restart machine here with printer on and connected 
# ! Re-check installed printers and ports here
# Re-add printer on correct port
#Add-Printer -Name "<NAME>" -DriverName "<DRIVER>" -PortName "USB001"
# ! list printers again and verify addition was successful
# Send test printjob
#Invoke-CimMethod -InputObject $(Get-CimInstance Win32_Printer -Filter "Name='<NAME>'") -MethodName PrintTestPage
