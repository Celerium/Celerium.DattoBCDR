function Export-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Exports the DattoBCDR BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-DattoBCDRModuleSettings cmdlet exports the DattoBCDR BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTOBCDR_BASE_URI,
        DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables or a secret store instead

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-DattoBCDRModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoBCDR configuration file located at:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Export-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoBCDR configuration file located at:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Export-DattoBCDRModuleSettings.html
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

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables or a more secure & cross-platform storage method"
        }

        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile

        $GlobalModuleVariables = @('DattoBCDRModuleBaseUri', 'DattoBCDRModuleBaseUriComplete', 'DattoBCDRModuleApiKey', 'DattoBCDRModuleApiSecretKey', 'DattoBCDRModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export DattoBCDR Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $DattoBCDRModuleApiSecretKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $DattoBCDRConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $DattoBCDRConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    DattoBCDRModuleBaseUri             = '$($DattoBCDRModuleBaseUri -replace "'","''")'
    DattoBCDRModuleBaseUriComplete     = '$($DattoBCDRModuleBaseUriComplete -replace "'","''")'
    DattoBCDRModuleApiKey              = '$($DattoBCDRModuleApiKey -replace "'","''")'
    DattoBCDRModuleApiSecretKey        = '$SecureString'
    DattoBCDRModuleJSONConversionDepth = '$DattoBCDRModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $DattoBCDRConfig -Force

    }

    end {}

}
