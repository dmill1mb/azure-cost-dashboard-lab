# Azure Cost Visibility Dashboard

A small Azure project that answers three questions: **What am I spending? Will I be warned before it gets too high? Who changed what?**

Built with Terraform, Azure Monitor, Logic Apps and an Azure Workbook.

![Cost Visibility Dashboard](screenshots/01-workbook.png)

## How it works

```
Subscription budget ($200/month, alerts at 25 / 50 / 100%)
        |
        v
Action group ----> Azure alert email
        |
        +--------> Logic App ----> formatted Gmail message

Subscription activity log ----> Log Analytics ----+
Cost Management Query API ------------------------+--> Azure Workbook
```

## What gets built

| Resource | Purpose | Built with |
|---|---|---|
| Resource group | Holds the project | Terraform |
| Log Analytics workspace | Stores the activity log | Terraform |
| Diagnostic setting | Sends Administrative, Security and Policy events to the workspace | Terraform |
| Action group | Decides who gets alerted | Terraform |
| Subscription budget | Alerts on actual spend at 25%, 50% and 100% | Terraform |
| Logic App (Consumption) | Formats the alert and sends it | Terraform (shell), portal designer (steps) |
| Gmail API connection | Lets the Logic App send mail | Portal |
| Workbook | The dashboard | Portal |

## Dashboard tiles

1. **Cost by service (month to date):** calls the Cost Management Query API through the Azure Resource Manager data source.
2. **Cost per day (this month):** the same API with daily granularity, shown as a bar chart.
3. **Recent changes (who did what):** a KQL query on `AzureActivity` for successful writes and deletes in the last 7 days.

The queries behind each tile are in [`workbook/queries.md`](workbook/queries.md).

## Alerts

![Budget thresholds](screenshots/02-budget.png)
![Logic App](screenshots/03-logic-app.png)
![Alert email](screenshots/04-alert-email.png)

The email above was triggered with the action group's **Budget** test, so its values are Azure sample data, not real spend.

The Logic App code, with IDs and email removed, is in [`logic-app/workflow.json`](logic-app/workflow.json).

## Deploy it yourself

You need Terraform, the Azure CLI, an Azure subscription and a Gmail account.

```powershell
az login
$env:TF_VAR_yourname               = "yourname"
$env:TF_VAR_alert_email            = "you@example.com"
$env:TF_VAR_budget_start_date      = "YYYY-MM-01T00:00:00Z"   # first day of the current month
$env:TF_VAR_logic_app_callback_url = "https://example.com"    # placeholder for the first step

terraform init
terraform apply -target="azurerm_logic_app_workflow.cost_alert"
```

Then:

1. In the Logic App designer, add the trigger **When an HTTP request is received** and the Gmail action **Send email (V2)**, then publish. Use `logic-app/workflow.json` as the reference.
2. Copy the trigger URL into `$env:TF_VAR_logic_app_callback_url`. It contains a signature, so never put it in a file.
3. Run `terraform apply`.
4. Verify the email address when Azure asks, then test the action group with a **Budget** sample alert.
5. Create the Workbook in the portal with the three tiles above.

## Problems I hit and fixed

| Problem | Cause | Fix |
|---|---|---|
| Budget returned 400 | Start date was before the current month | Updated the date and added a variable validation |
| Budgets page looked empty | Portal scope was the billing account | Switched the scope to the subscription |
| Action group test failed | Email receiver was not verified | Verified the address |
| Gmail step returned 403 | Google permission boxes were unchecked | Signed in again and granted them |
| Plan wanted to erase the Gmail connection | The designer changes the Logic App outside Terraform | `lifecycle { ignore_changes = [parameters, workflow_parameters] }` |
| Alert email showed expressions as text | Expressions were typed into the field | Entered them in the expression (fx) box |
| No "Cost Management" metric in Workbooks | Cost is not an Azure Monitor metric | Queried the Cost Management API instead |

## Things to know

- The activity log reaches Log Analytics only from the day the diagnostic setting is turned on.
- Budgets send warnings. They do not stop spending.
- The Workbook and Gmail connection are not in Terraform. Delete them in the portal before `terraform destroy`.

## Possible improvements

- Manage the Workbook with Terraform.
- Put the budget name and threshold in the email subject.
