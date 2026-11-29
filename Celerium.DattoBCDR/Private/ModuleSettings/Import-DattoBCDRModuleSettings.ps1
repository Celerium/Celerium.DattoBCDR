function Import-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Imports the DattoBCDR BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-DattoBCDRModuleSettings cmdlet imports the DattoBCDR BaseURI, API, & JSON configuration
        information stored in the DattoBCDR configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

        The DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-DattoBCDRModuleSettings

        Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the DattoBCDR configuration file is:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Import-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the DattoBCDR configuration file in this example is:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Import-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [Alias('DattoBCDRConfFile')]
        [string]$DattoBCDRConfigFile = 'config.psd1'
    )

    begin {

        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "DattoBCDRModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "DattoBCDRModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $DattoBCDRConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $DattoBCDRConfig -ErrorAction Stop

                Set-Variable -Name "DattoBCDRModuleBaseUri"           -Value $TempConfig.DattoBCDRModuleBaseUri             -Option ReadOnly -Scope Global -Force
                Set-Variable -Name "DattoBCDRModuleBaseUriComplete"   -Value $TempConfig.DattoBCDRModuleBaseUriComplete     -Option ReadOnly -Scope Global -Force

                if ($TempConfig.DattoBCDRModuleJSONConversionDepth) {
                    Set-Variable -Name "DattoBCDRModuleJSONConversionDepth" -Value ([int]$TempConfig.DattoBCDRModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.DattoBCDRModuleApiKey) {
                    Set-Variable -Name "DattoBCDRModuleApiKey"        -Value $TempConfig.DattoBCDRModuleApiKey -Option ReadOnly -Scope Global -Force
                }

                if ($TempConfig.DattoBCDRModuleApiSecretKey) {
                    $SecretKey = ConvertTo-SecureString $TempConfig.DattoBCDRModuleApiSecretKey
                    Set-Variable -Name "DattoBCDRModuleApiSecretKey"  -Value $SecretKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.DattoBCDR Module configuration loaded successfully from [ $DattoBCDRConfig ]"
            }
            catch {
                Write-Warning "The Celerium.DattoBCDR Module configuration at [ $DattoBCDRConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $DattoBCDRConfig ] run Add-DattoBCDRAPIKey & Add-DattoBCDRBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:DATTOBCDR_BASE_URI) {
            try { Add-DattoBCDRBaseURI -BaseUri $env:DATTOBCDR_BASE_URI }
            catch { Write-Warning "The DATTOBCDR_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:DATTOBCDR_API_KEY_PUBLIC -and $env:DATTOBCDR_API_KEY_SECRET) {
            Add-DattoBCDRAPIKey -ApiKeyPublic $env:DATTOBCDR_API_KEY_PUBLIC -ApiKeySecret $env:DATTOBCDR_API_KEY_SECRET
        }
        elseif ($env:DATTOBCDR_API_KEY_PUBLIC -or $env:DATTOBCDR_API_KEY_SECRET) {
            Write-Warning 'Both the DATTOBCDR_API_KEY_PUBLIC & DATTOBCDR_API_KEY_SECRET environment variables must be set, the API keys were not loaded from the environment'
        }

    }

    end {}

}
