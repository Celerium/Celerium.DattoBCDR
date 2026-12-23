---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: SaaS
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSApplication.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRSaaSApplication
---

# Get-DattoBCDRSaaSApplication

## SYNOPSIS

Get SaaS Protection backup data for the given customer

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRSaaSApplication [-SaasCustomerId] <long> [-DaysUntil <long>] [-Raw]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRSaaSApplication cmdlet invokes the GET method of the /v1/saas/{saasCustomerId}/applications endpoint (Get SaaS Protection backup data for the given customer)

If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRSaaSApplication -SaasCustomerId 12345
```

Returns the result of the /v1/saas/{saasCustomerId}/applications endpoint

## PARAMETERS

### -DaysUntil

Days until the report should be generated

```yaml
Type: System.Int64
DefaultValue: 0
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

### -SaasCustomerId

The ID of the SaaS Protection customer

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases:
- Id
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

### System.Int64

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v1/saas/{saasCustomerId}/applications


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSApplication.html)
