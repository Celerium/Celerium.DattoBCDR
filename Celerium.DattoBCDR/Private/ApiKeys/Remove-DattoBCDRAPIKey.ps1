function Remove-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Removes the API public & secret keys from the global variables

    .DESCRIPTION
        The Remove-DattoBCDRAPIKey cmdlet removes the API public & secret keys
        from the global variables

    .EXAMPLE
        Remove-DattoBCDRAPIKey

        Removes the API public & secret keys from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoBCDRModuleApiKey -or [bool]$DattoBCDRModuleApiSecretKey) {
            if ($PSCmdlet.ShouldProcess('DattoBCDRModuleApiKey, DattoBCDRModuleApiSecretKey')) {
                Remove-Variable -Name 'DattoBCDRModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoBCDRModuleApiSecretKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Datto BCDR API keys are not set. Nothing to remove" }

    }

    end {}

}
