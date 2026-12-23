---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: SaaS
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Set-DattoBCDRSaaSBulkSeatChange.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: PUT
PlatyPS schema version: 2024-05-01
title: Set-DattoBCDRSaaSBulkSeatChange
---

# Set-DattoBCDRSaaSBulkSeatChange

## SYNOPSIS

Bulk seats assignment

## SYNTAX

### __AllParameterSets

```
Set-DattoBCDRSaaSBulkSeatChange [-SaasCustomerId] <long> [-ExternalSubscriptionId] <string>
 -ActionType <string> -Ids <string[]> -SeatType <string> [-Raw] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-DattoBCDRSaaSBulkSeatChange cmdlet invokes the PUT method of the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint (Bulk seats assignment)

If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

This is a write function.
It changes data in Datto.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 12345 -ExternalSubscriptionId '1234567890' -ActionType 'License' -Ids '1234567890' -SeatType 'User' -WhatIf
```

Shows the PUT request to the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint without sending it

## PARAMETERS

### -ActionType

The action to apply to the seats

Allowed values:
'License', 'Unlicense', 'Pause'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- action_type
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -ExternalSubscriptionId

The external subscription ID of the desired customer

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Ids

The remote IDs of the seats to change

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- RemoteId
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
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

The ID of the desired SaaS Protection customer

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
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

### -SeatType

The type of seat to change

Allowed values:
'User', 'SharedMailbox', 'Site', 'TeamSite', 'SharedDrive', 'Team'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- seat_type
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### System.Int64

{{ Fill in the Description }}

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : PUT /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Set-DattoBCDRSaaSBulkSeatChange.html)
