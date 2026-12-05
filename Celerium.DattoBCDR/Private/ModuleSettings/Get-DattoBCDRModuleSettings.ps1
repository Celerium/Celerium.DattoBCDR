function Get-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Gets the saved DattoBCDR configuration settings

    .DESCRIPTION
        The Get-DattoBCDRModuleSettings cmdlet gets the saved DattoBCDR configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the DattoBCDR configuration file

    .EXAMPLE
        Get-DattoBCDRModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-DattoBCDRModuleSettings

        The default location of the DattoBCDR configuration file is:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Get-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the DattoBCDR configuration file in this example is:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [Alias('DattoBCDRConfFile')]
        [string]$DattoBCDRConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile
    }

    process {

        if (Test-Path -Path $DattoBCDRConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $DattoBCDRConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $DattoBCDRConfigPath -Filename $DattoBCDRConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $DattoBCDRConfig ]"
        }

    }

    end {}

}