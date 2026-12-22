function Remove-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Removes the stored DattoBCDR configuration folder

    .DESCRIPTION
        The Remove-DattoBCDRModuleSettings cmdlet removes the DattoBCDR folder and its files
        This cmdlet also has the option to remove sensitive DattoBCDR variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigPath
        Define the location of the DattoBCDR configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER AndVariables
        Define if sensitive DattoBCDR variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-DattoBCDRModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the DattoBCDR configuration folder is:
            $env:USERPROFILE\Celerium.DattoBCDR

    .EXAMPLE
        Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive DattoBCDR variables exist then they are removed as well

        The location of the DattoBCDR configuration folder in this example is:
            C:\Celerium.DattoBCDR

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $DattoBCDRConfigPath)  {

            if ($PSCmdlet.ShouldProcess($DattoBCDRConfigPath, 'Remove the Celerium.DattoBCDR configuration folder')) {

                try {
                    Remove-Item -Path $DattoBCDRConfigPath -Recurse -Force -ErrorAction Stop
                }
                catch {
                    Write-Error "The Celerium.DattoBCDR configuration folder could not be removed from [ $DattoBCDRConfigPath ]: $($_.Exception.Message)"
                    return
                }

                if ($AndVariables) {
                    Remove-DattoBCDRAPIKey
                    Remove-DattoBCDRBaseURI
                }

                if (!(Test-Path $DattoBCDRConfigPath)) {
                    Write-Output "The Celerium.DattoBCDR configuration folder has been removed successfully from [ $DattoBCDRConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.DattoBCDR configuration folder could not be removed from [ $DattoBCDRConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $DattoBCDRConfigPath ]"
        }

    }

    end {}

}