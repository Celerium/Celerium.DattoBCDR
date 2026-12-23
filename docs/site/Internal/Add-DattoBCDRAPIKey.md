---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRAPIKey.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-DattoBCDRAPIKey
---

# Add-DattoBCDRAPIKey

## SYNOPSIS

Sets the API public & secret keys used to authenticate all API calls

## SYNTAX

### AsPlainText (Default)

```
Add-DattoBCDRAPIKey [-ApiKeyPublic] <string> [[-ApiKeySecret] <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-DattoBCDRAPIKey [-ApiKeyPublic] <string> -ApiKeySecretSecureString <securestring>
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-DattoBCDRAPIKey

## DESCRIPTION

The Add-DattoBCDRAPIKey cmdlet sets the API public & secret keys which are used to
authenticate all API calls made to the Datto BCDR API

The public key is stored in memory as plain text & the secret key is stored in memory
as a SecureString

Datto API keys are created in the Datto Partner Portal
    Admin > Integrations > API Keys

The keys are sent using basic authentication, the public key is the username & the
secret key is the password

Use keys that are restricted to the minimum organizations that are required

## EXAMPLES

### EXAMPLE 1

```powershell
Add-DattoBCDRAPIKey -ApiKeyPublic '12345'
```

Uses '12345' as the public key & prompts to enter in the secret key which
will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecret '123456789'
```

Converts the secret key to a SecureString and stores both keys in global variables

### EXAMPLE 3

```powershell
'123456789' | Add-DattoBCDRAPIKey -ApiKeyPublic '12345'
```

The secret key is passed in from the pipeline

### EXAMPLE 4

```powershell
Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecretSecureString (Read-Host -AsSecureString)
```

Stores an existing SecureString object as the secret key

## PARAMETERS

### -ApiKeyPublic

Defines your API public key

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecret

Defines your API secret key as plain text

If neither ApiKeySecret nor ApiKeySecretSecureString is defined the cmdlet will prompt
you to enter the secret key which will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: 1
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecretSecureString

Input a SecureString object containing the API secret key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRAPIKey.html)
