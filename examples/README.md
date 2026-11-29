<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoBCDR/refs/heads/main/.github/images/PoSHGallery_Celerium.DattoBCDR.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.DattoBCDR_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoBCDR/)
- :book: Datto's REST API documentation can be found in the [Datto REST API guide](https://continuity.datto.com/help/Content/kb/DBMA/KB400000010980.htm)

Every example only uses read-only (GET) requests and needs version 2.0.0 or later of the module.

|Script                                                                  |Description                                                                  |
|------------------------------------------------------------------------|-----------------------------------------------------------------------------|
|[Invoke-DeviceInventoryExample.ps1](Invoke-DeviceInventoryExample.ps1)  |Returns an inventory of every device with its agent, share, & alert counts   |
|[Get-DattoBCDRAgentReport](Get-DattoBCDRAgentReport)                    |Creates a CSV & HTML report of the agents that are protected by each device  |
|[Get-DattoBCDRDeviceReport](Get-DattoBCDRDeviceReport)                  |Creates a CSV & HTML report of every device                                  |

```posh
# The base uri & API keys can also come from Export-DattoBCDRModuleSettings or the DATTOBCDR_* environment variables
.\Invoke-DeviceInventoryExample.ps1 -ApiKeyPublic '12345' -ApiKeySecret (Read-Host -AsSecureString) -Verbose

.\Get-DattoBCDRDeviceReport\Get-DattoBCDRDeviceReport.ps1 -ApiKeyPublic '12345' -ApiKeySecret '12345' -Report All -ShowReport
```

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.DattoBCDR](https://github.com/Celerium/Celerium.DattoBCDR) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>

---

## Agent Reports

![Agent Reports](https://raw.githubusercontent.com/Celerium/Celerium.DattoBCDR/main/.github/images/Celerium_DattoAgentsReport.png)

## Device Reports

![Device Reports](https://raw.githubusercontent.com/Celerium/Celerium.DattoBCDR/main/.github/images/Celerium_DattoDevicesReport.png)
