function Add-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Sets the API public & secret keys used to authenticate all API calls

    .DESCRIPTION
        The Add-DattoBCDRAPIKey cmdlet sets the API public & secret keys which are used to
        authenticate all API calls made to the Datto BCDR API

        The public key is stored in memory as plain text & the secret key is stored in memory
        as a SecureString

        Datto API keys are created in the Datto Partner Portal
            Admin > Integrations > API Keys

        The keys are sent using basic authentication, the public key is the username & the
        secret key is the password

        Use keys that are restricted to the minimum organizations that are required

    .PARAMETER ApiKeyPublic
        Defines your API public key

    .PARAMETER ApiKeySecret
        Defines your API secret key as plain text

        If neither ApiKeySecret nor ApiKeySecretSecureString is defined the cmdlet will prompt
        you to enter the secret key which will be stored as a SecureString

    .PARAMETER ApiKeySecretSecureString
        Input a SecureString object containing the API secret key

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345'

        Uses '12345' as the public key & prompts to enter in the secret key which
        will be stored as a SecureString

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecret '123456789'

        Converts the secret key to a SecureString and stores both keys in global variables

    .EXAMPLE
        '123456789' | Add-DattoBCDRAPIKey -ApiKeyPublic '12345'

        The secret key is passed in from the pipeline

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecretSecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the secret key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-DattoBCDRAPIKey')]
    Param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$ApiKeyPublic,

        [Parameter(Mandatory = $false, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKeySecret,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecretSecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKeySecret) {
                    $SecureString = ConvertTo-SecureString $ApiKeySecret -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API secret key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecretSecureString }

        }

        Set-Variable -Name 'DattoBCDRModuleApiKey'          -Value $ApiKeyPublic -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoBCDRModuleApiSecretKey'    -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
