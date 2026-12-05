function Remove-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Removes the Datto BCDR base URI global variable

    .DESCRIPTION
        The Remove-DattoBCDRBaseURI cmdlet removes the Datto BCDR base URI from
        the global variable

    .EXAMPLE
        Remove-DattoBCDRBaseURI

        Removes the Datto BCDR base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$DattoBCDRModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('DattoBCDRModuleBaseUri')) {
                    Remove-Variable -Name "DattoBCDRModuleBaseUri" -Scope Global -Force
                    Remove-Variable -Name "DattoBCDRModuleBaseUriComplete" -Scope Global -Force
                }
            }
            $false  { Write-Warning "The Datto BCDR base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}