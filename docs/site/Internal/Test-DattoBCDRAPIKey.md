---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Test-DattoBCDRAPIKey.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-DattoBCDRAPIKey
---

# Test-DattoBCDRAPIKey

## SYNOPSIS

Test the Datto BCDR API public & secret keys

## SYNTAX

### Test (Default)

```
Test-DattoBCDRAPIKey [[-BaseUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Test-DattoBCDRAPIKey cmdlet tests the base URI & API keys that
are defined by the Add-DattoBCDRBaseURI & Add-DattoBCDRAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test makes a single GET request to the /v1/bcdr/device endpoint that
only asks for one device

A 200 status code means the base URI & API keys are valid.
A 401 status code means
the API keys were not accepted & a 403 status code means the keys are valid but are
not allowed to read devices

## EXAMPLES

### EXAMPLE 1

```powershell
Test-DattoBCDRAPIKey
```

Tests the base URI & API keys that are defined by the
Add-DattoBCDRBaseURI & Add-DattoBCDRAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-DattoBCDRAPIKey -BaseUri https://myapi.gateway.celerium.org
```

Tests the defined base URI & the API keys that were defined by
the Add-DattoBCDRAPIKey cmdlet

The full test uri in this example is:
    https://myapi.gateway.celerium.org/v1/bcdr/device?_perPage=1

## PARAMETERS

### -BaseUri

Define the base URI for the Datto BCDR API connection
using Datto's URI or a custom URI

By default the value used is the one defined by the
Add-DattoBCDRBaseURI function

```yaml
Type: System.String
DefaultValue: $DattoBCDRModuleBaseUri
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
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

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Test-DattoBCDRAPIKey.html)
