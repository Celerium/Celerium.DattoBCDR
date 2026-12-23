---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRAPIKey.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRAPIKey
---

# Get-DattoBCDRAPIKey

## SYNOPSIS

Gets the Datto BCDR API public & secret keys

## SYNTAX

### Index (Default)

```
Get-DattoBCDRAPIKey [-AsPlainText] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRAPIKey cmdlet gets the Datto BCDR API public & secret keys from
the global variables and returns them as an object

By default the secret key is returned as a SecureString

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRAPIKey
```

Gets the API public & secret keys and returns them as an object with the
secret key as a SecureString

### EXAMPLE 2

```powershell
Get-DattoBCDRAPIKey -AsPlainText
```

Gets the API public & secret keys and returns them as an object with the
secret key as plain text

## PARAMETERS

### -AsPlainText

Decrypt and return the API secret key in plain text

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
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

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRAPIKey.html)
