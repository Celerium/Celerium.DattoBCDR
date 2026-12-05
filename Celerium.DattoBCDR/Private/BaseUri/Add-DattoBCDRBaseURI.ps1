function Add-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Datto BCDR API connection

    .DESCRIPTION
        The Add-DattoBCDRBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme and host of the URL are kept, the API paths such as
        /v1/bcdr/device are added by each function. This means an older base URI
        such as https://api.datto.com/v1 is also accepted

    .PARAMETER BaseURI
        Sets the base URI for the Datto BCDR API connection

        The URL must use https

        Default value: https://api.datto.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US'

        US = https://api.datto.com

    .EXAMPLE
        Add-DattoBCDRBaseURI

        The base URI will use https://api.datto.com

    .EXAMPLE
        Add-DattoBCDRBaseURI -DataCenter US

        The base URI will use https://api.datto.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-DattoBCDRBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-DattoBCDRBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://api.datto.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://api.datto.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://api.datto.com"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Authority)

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'DattoBCDRModuleBaseUri'          -Value $NormalizedUri               -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoBCDRModuleBaseUriComplete'  -Value ($NormalizedUri + '/v1')     -Option ReadOnly -Scope Global -Force

    }

    end {}

}
