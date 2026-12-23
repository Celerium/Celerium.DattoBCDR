---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: SaaS
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSDomain.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRSaaSDomain
---

# Get-DattoBCDRSaaSDomain

## SYNOPSIS

Get SaaS Protection data about what domains are being protected

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRSaaSDomain [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRSaaSDomain cmdlet invokes the GET method of the /v1/saas/domains endpoint (Get SaaS Protection data about what domains are being protected)

Results are filtered if your API key is restricted to an organization.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRSaaSDomain
```

Returns the result of the /v1/saas/domains endpoint

## PARAMETERS

### -Raw

Returns the full API response (pagination & data) instead of only the data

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

Endpoint : GET /v1/saas/domains


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSDomain.html)
