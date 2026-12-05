---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-DattoBCDRQueryString|N/A|Yes||
|Internal||GET|Get-DattoBCDRUriParameter|N/A|Yes||
|Internal||GET|Invoke-DattoBCDRRequest|N/A|Yes||
|Internal||PUT|Add-DattoBCDRAPIKey|N/A|Yes||
|Internal||GET|Get-DattoBCDRAPIKey|N/A|Yes||
|Internal||DELETE|Remove-DattoBCDRAPIKey|N/A|Yes||
|Internal||GET|Test-DattoBCDRAPIKey|N/A|Yes||
|Internal||PUT|Add-DattoBCDRBaseURI|N/A|Yes||
|Internal||GET|Get-DattoBCDRBaseURI|N/A|Yes||
|Internal||DELETE|Remove-DattoBCDRBaseURI|N/A|Yes||
|Internal||PUT|Export-DattoBCDRModuleSettings|N/A|Yes||
|Internal||GET|Get-DattoBCDRModuleSettings|N/A|Yes||
|Internal||GET|Import-DattoBCDRModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-DattoBCDRModuleSettings|N/A|Yes||
|BCDR|/v1/bcdr/agent|GET|Get-DattoBCDRAgent|Get-DattoBCDRAgentReport|Yes|Parameter set List|
|BCDR|/v1/bcdr/device/{serialNumber}/alert|GET|Get-DattoBCDRAlert|Invoke-DeviceInventoryExample|Yes||
|BCDR|/v1/bcdr/device/{serialNumber}/asset/agent|GET|Get-DattoBCDRAgent|Get-DattoBCDRAgentReport|Yes|Parameter set BySerialNumber|
|BCDR|/v1/bcdr/device/{serialNumber}/asset/share|GET|Get-DattoBCDRShare||Yes||
|BCDR|/v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest|GET|Get-DattoBCDRAssetScreenshot||Yes|Binary response|
|BCDR|/v1/bcdr/device/{serialNumber}/asset/{volumeName}|GET|Get-DattoBCDRAsset|Invoke-DeviceInventoryExample|Yes|Parameter set ById|
|BCDR|/v1/bcdr/device/{serialNumber}/asset|GET|Get-DattoBCDRAsset|Invoke-DeviceInventoryExample|Yes|Parameter set List|
|BCDR|/v1/bcdr/device/{serialNumber}/vm-restores|GET|Get-DattoBCDRVMRestore||Yes||
|BCDR|/v1/bcdr/device/{serialNumber}|GET|Get-DattoBCDRDevice|Get-DattoBCDRDeviceReport|Yes|Parameter set ById|
|BCDR|/v1/bcdr/device|GET|Get-DattoBCDRDevice|Get-DattoBCDRDeviceReport|Yes|Parameter set List|
|DTC|/v1/dtc/agent/{agentUuid}/bandwidth|PUT|Set-DattoBCDRDTCBandwidth||Yes|Write|
|DTC|/v1/dtc/assets|GET|Get-DattoBCDRDTCAsset||Yes|Parameter set List|
|DTC|/v1/dtc/rmm-templates|GET|Get-DattoBCDRDTCRMMTemplate||Yes||
|DTC|/v1/dtc/storage-pool|GET|Get-DattoBCDRDTCStoragePool||Yes||
|DTC|/v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest|GET|Get-DattoBCDRDTCAssetScreenshot||Yes|Binary response|
|DTC|/v1/dtc/{clientId}/assets/{assetUuid}|GET|Get-DattoBCDRDTCAsset||Yes|Parameter set ById|
|DTC|/v1/dtc/{clientId}/assets|GET|Get-DattoBCDRDTCClientAsset||Yes||
|Reporting|/v1/report/activity-log|GET|Get-DattoBCDRActivityLog||Yes||
|SaaS|/v1/saas/domains|GET|Get-DattoBCDRSaaSDomain||Yes||
|SaaS|/v1/saas/{saasCustomerId}/applications|GET|Get-DattoBCDRSaaSApplication||Yes||
|SaaS|/v1/saas/{saasCustomerId}/seats|GET|Get-DattoBCDRSaaSSeat||Yes||
|SaaS|/v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange|PUT|Set-DattoBCDRSaaSBulkSeatChange||Yes|Write|
