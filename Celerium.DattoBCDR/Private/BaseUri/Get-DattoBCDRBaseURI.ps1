function Get-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Shows the Datto BCDR base URI

    .DESCRIPTION
        The Get-DattoBCDRBaseURI cmdlet shows the DattoBCDR base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the default API path (/v1)

    .EXAMPLE
        Get-DattoBCDRBaseURI

        Shows the Datto BCDR base URI value defined in the global variable

    .EXAMPLE
        Get-DattoBCDRBaseURI -AndApiUri

        Shows the Datto BCDR base URI value with the default API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$DattoBCDRModuleBaseUri) {
            if ($AndApiUri) { $DattoBCDRModuleBaseUriComplete }
            else { $DattoBCDRModuleBaseUri }
        }
        else { Write-Warning "The Datto BCDR base URI is not set. Run Add-DattoBCDRBaseURI to set the base URI." }

    }

    end {}

}
