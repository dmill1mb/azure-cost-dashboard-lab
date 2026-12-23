# Workbook queries

The dashboard was built in the portal. These are the three queries behind its tiles.
A `Subscription` parameter at the top of the workbook supplies `{Subscription}`.

## Tiles 1 and 2: Azure Resource Manager data source

- Method: `POST`
- Path: `{Subscription}/providers/Microsoft.CostManagement/query`
- URL parameter: `api-version=2023-11-01`
- Result format: JSON Path, table `$.properties.rows`

### Cost by service (month to date)

Columns: Cost `$[0]`, Service `$[1]`, Currency `$[2]`. Visualization: table with a bar on Cost.

```json
{
  "type": "ActualCost",
  "timeframe": "MonthToDate",
  "dataset": {
    "granularity": "None",
    "aggregation": { "totalCost": { "name": "PreTaxCost", "function": "Sum" } },
    "grouping": [ { "type": "Dimension", "name": "ServiceName" } ]
  }
}
```

### Cost per day (this month)

Columns: Cost `$[0]`, Date `$[1]`, Currency `$[2]`. Date is a String with regex `(\d{4})(\d{2})(\d{2})` replaced by `$1-$2-$3`. Visualization: bar chart (categorical).

```json
{
  "type": "ActualCost",
  "timeframe": "MonthToDate",
  "dataset": {
    "granularity": "Daily",
    "aggregation": { "totalCost": { "name": "PreTaxCost", "function": "Sum" } }
  }
}
```

## Tile 3: Recent changes (who did what)

Data source: Logs (Analytics) on the Log Analytics workspace, last 7 days.

```kusto
AzureActivity
| where TimeGenerated > ago(7d)
| where CategoryValue == "Administrative" and ActivityStatusValue == "Success"
| where OperationNameValue endswith "/write" or OperationNameValue endswith "/delete"
| project TimeGenerated, Caller, OperationNameValue, ResourceGroup
| order by TimeGenerated desc
| take 50
```
