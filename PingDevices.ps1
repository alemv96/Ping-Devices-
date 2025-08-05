<#
 Author: Alejandro Veloz
 Date: 01/27/2025
 .DESCRIPTION
    This script will let you PING all the devices within your store and if the device is online, it will create a folder called devices
    and in there there will be two files: OnlineDevices and Offline Devices. 
.SYNOPSIS
    This script will let you ping all the devices in your store.
#>

<#
    NOTES:
        - Need to keep XML files and .ps1 file together. 
        
#>
#Ping devices function. 
function Test-Ping{
    param(
        [string]$IPAddress
    ) 
        #ping the computer 
        $pingResult = Test-Connection -ComputerName $IPAddress -Count 1 -Quiet

    return $pingResult
}

#main script:
function main{

    # Ask the user if they are working on an NSO or Dealer:
    $storeOpt = Read-Host "are you working on a dealer or an NSO? (Please type dealer or nso)"
    
        #check user answer:
        if ($storeOpt -notin @('dealer', 'nso')){
            Write-Host "Your input is invalid, please make sure to enter either a 'Dealer' or 'NSO'" -ForegroundColor Red
            return
        }

    #Determine which XML file we are going to use:
    $xmlFilePath = $PSScriptRoot + "\" + "${storeOpt}_Devices.xml"
    #write-host $xmlFilePath
        
    $vlan7 = Read-Host "Enter XXX.YYY octets for VLAN7 devices" #VLAN7 Octects.
    $vlan9 = Read-Host "Enter XXX.YYY octets for VLAN9 devices" #VLAN9 Octets.
    $vlan10 = Read-Host "Enter XXX.YYY octets for VLAN10 devices" #VLAN10 Octets.

    # I will validate at some point, not yet
    # Validate octets input
    if (-not ($vlan7 -match '^\d{1,3}\.\d{1,3}$' -and
              $vlan9 -match '^\d{1,3}\.\d{1,3}$' -and
              $vlan10 -match '^\d{1,3}\.\d{1,3}$')) {
        Write-Host "Invalid VLAN octets entered. Use the format 'XX.YYY'." -ForegroundColor Red
        return
    }

    #load content from the XML file:
    $devicesXML = [xml](Get-Content -Path $xmlFilePath)
    #Write-Host $devicesXML

    Write-Host "Please wait, this may take a couple minutes..."
    
    #Replace the Octets in the IP file:
    foreach ($device in $devicesXML.Devices.Device){
        #write-host $device.VLAN
        $ipAddress = $device.IP

            if($device.VLAN -eq 7){
                $device.IP = $ipAddress -replace 'XXX.YYY' , $vlan7
            }elseif($device.VLAN -eq 9){
                $device.IP = $ipAddress -replace 'XXX.YYY' , $vlan9 
            }elseif ($device.VLAN -eq 10) {
                $device.IP = $ipAddress -replace 'XXX.YYY' , $vlan10
            }
    }

    #Get User's desktop folder:
    $desktopPath = [Environment]::GetFolderPath("Desktop")
    $onlineFile = Join-Path $desktopPath "onlineDevices.txt"
    $offlineFile = Join-Path $desktopPath "offlineDevices.txt"

    #create\overwrite the files:
    Remove-Item -Path $onlineFile, $offlineFile -ErrorAction SilentlyContinue
    New-Item -Path $onlineFile -ItemType File | Out-Null
    New-Item -Path $offlineFile -ItemType File | Out-Null
    
    #Ping each device:
    foreach ($device in $devicesXML.Devices.Device){
        $IPAddress = $device.IP
        $deviceName = $device.Name

        if (Test-Ping -IPAddress $IPAddress){
            "$IPAddress - $deviceName" | Out-File -FilePath $onlineFile -Append
        }else{
            "$IPAddress - $deviceName" | Out-File -FilePath $offlineFile -Append
        }
    }

    Write-Host "Ping results saved to '$onlineFile' and '$offlineFile' on your desktop." -ForegroundColor Green
    Read-Host "Press any key to get out..."
}

#call main code:
main
