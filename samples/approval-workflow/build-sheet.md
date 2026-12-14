# Purchase approval flow: build sheet

Sample by Rozie Built (roziebuilt.com). Made-up company: Cedar Ridge Supply Co.

**What it does:** someone adds a request to the Purchase Requests list. Their manager approves or rejects it in Teams or Outlook. Requests over the finance limit go to finance next. The list is updated at each step and the requester gets an email with the result.

**Licenses:** standard connectors only (SharePoint, Approvals, Office 365 Users, Office 365 Outlook, Microsoft Teams), so Microsoft 365 business licenses are enough. No premium connectors.

## 1. The list

Create a list called **Purchase Requests** with the columns in `request-list-columns.csv`. Turn on versioning (List settings > Versioning settings) so every status change is kept.

## 2. The flow

Type: **Automated cloud flow**. Name: `Purchase request approval`.

| # | Action | Settings |
|---|--------|----------|
| 1 | SharePoint: **When an item is created** | Site: Operations, List: Purchase Requests |
| 2 | Initialize variable `FinanceLimit` (Integer) | `5000` |
| 3 | Initialize variable `FinanceEmail` (String) | `finance@contoso.com` (a mail-enabled group is best) |
| 4 | Office 365 Users: **Get manager (V2)** | User (UPN): `triggerOutputs()?['body/Author/Email']` |
| 5 | SharePoint: **Update item** | Status: `Waiting on manager`, Manager Claims: `outputs('Get_manager_(V2)')?['body/mail']` |
| 6 | Teams: **Post card in a chat or channel** (optional) | Post as Flow bot, card from `teams-request-card.json`, to the team's Purchasing channel |
| 7 | Approvals: **Start and wait for an approval** | Type: Approve/Reject - First to respond. Title: `Purchase: @{triggerOutputs()?['body/Title']} (@{formatNumber(triggerOutputs()?['body/Amount'],'C0','en-US')})`. Assigned to: manager's mail from step 4. Details: vendor, amount, cost center, justification. Item link: `triggerOutputs()?['body/{Link}']` |
| 8 | **Condition** `Manager approved` | `outputs('Start_and_wait_for_an_approval')?['body/outcome']` is equal to `Approve` |

**If no (manager rejected):**

| # | Action | Settings |
|---|--------|----------|
| 9a | SharePoint: **Update item** | Status: `Rejected`, Manager decision: `Rejected`, Approver comments: `first(outputs('Start_and_wait_for_an_approval')?['body/responses'])?['comments']`, Decided on: `utcNow()` |
| 10a | Outlook: **Send an email (V2)** | To: requester. Subject: `Purchase request not approved: @{triggerOutputs()?['body/Title']}`. Body includes the comments. |

**If yes (manager approved):**

| # | Action | Settings |
|---|--------|----------|
| 9b | SharePoint: **Update item** | Manager decision: `Approved` |
| 10b | **Condition** `Needs finance` | `triggerOutputs()?['body/Amount']` is greater than `variables('FinanceLimit')` |
| 11b | (yes) Update item Status `Waiting on finance`, then **Start and wait for an approval** assigned to `variables('FinanceEmail')`, then a Condition on its outcome, same pattern as steps 8 to 10 |
| 12b | (no, or finance approved) **Update item** | Status: `Approved`, Decided on: `utcNow()` |
| 13b | Outlook: **Send an email (V2)** | To: requester. Subject: `Purchase request approved: @{triggerOutputs()?['body/Title']}` |

## 3. Reminders and time-outs

- On each **Start and wait for an approval**, open Settings and set Timeout to `P5D` (5 days).
- Add a parallel branch after it, set its **Configure run after** to "has timed out", and send the approver a reminder email, then restart the approval or set Status to `Waiting on manager (reminded)`.
- Approvers can answer from the Approvals app in Teams, the actionable email in Outlook, or the Power Automate mobile app.

## 4. Things to agree with the client

- The finance limit and who approves above it (a person or a group)
- What happens when someone has no manager in Entra ID (fallback approver)
- Whether a rejected request can be edited and resubmitted (a second flow on "When an item is modified" with a Status check)
- Who can see all requests (list permissions) and whether requesters see only their own (List settings > Advanced settings > Item-level permissions)

## 5. Test plan

1. Request under the limit, manager approves: Status ends `Approved`, one email.
2. Request over the limit, manager and finance approve: two approvals, Status `Approved`.
3. Manager rejects with a comment: Status `Rejected`, comment in the email and the list.
4. Finance rejects: Status `Rejected`, finance decision filled.
5. No answer in 5 days: reminder goes out.
