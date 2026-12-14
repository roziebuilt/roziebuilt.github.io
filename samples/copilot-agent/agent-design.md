# Helpdesk agent design (Copilot Studio)

Sample by Rozie Built (roziebuilt.com). Made-up company: Cedar Ridge Supply Co.

## Purpose

Answer common IT and HR questions in Microsoft Teams, any time, from the company's own SharePoint pages. Open a ticket when the answer isn't enough, and hand off to a person when asked.

## Agent instructions (as set in Copilot Studio)

> You help Cedar Ridge staff with IT and HR questions. Answer only from the connected knowledge sources. Keep answers short and in plain words, with steps numbered. Always show the source page. If the sources don't answer the question, say so and offer to open a ticket. Never ask for passwords, codes or personal details beyond the person's name and email. For pay, medical or personal HR matters, offer to connect the person with HR instead of answering.

## Knowledge sources

| Source | What's in it | Who can see it |
|--------|--------------|----------------|
| SharePoint: IT help site, Pages library | How-to guides: password reset, VPN, printers, new device requests | All staff |
| SharePoint: HR site, Policies library | Handbook, time off, holidays, benefits overview | All staff |

Answers respect SharePoint permissions: people only get answers from pages they can already open.

## Topics

| Topic | Trigger phrases (examples) | What it does |
|-------|----------------------------|--------------|
| Password reset | forgot my password, locked out, reset password | Steps for self-service reset with a link to the reset page; ticket if it fails |
| VPN not connecting | VPN won't connect, can't reach files from home | Three checks, then a ticket with the error text |
| Request a new device | need a new laptop, broken monitor, new phone | Collects device type and reason, opens a ticket (flow) |
| Create a ticket | open a ticket, report a problem, I need IT | Asks category and details, calls the Create helpdesk ticket flow, returns the ticket number |
| Talk to a person | talk to someone, human, agent please | Posts the conversation to the Helpdesk channel in Teams and tells the person who will reply |
| Conversational boosting (system) | anything else | Generative answer from the knowledge sources, with citations |
| Fallback | no answer found | Says what it searched and offers a ticket |

## Actions

**Create helpdesk ticket** (Power Automate, "When an agent calls the flow"):
1. Inputs: Category (text), Details (text), Requester (text, from `System.User.Email`)
2. SharePoint **Create item** in `Helpdesk Tickets` (Title = Category, Details, Requester, Status = New)
3. Teams **Post message in a chat or channel** to the Helpdesk channel with a link to the item
4. **Respond to the agent** with TicketNumber = `concat('HD-', outputs('Create_item')?['body/ID'])`

## Security and privacy

- Authentication: "Authenticate with Microsoft", so the agent knows who is asking and respects their SharePoint permissions
- Channel: Microsoft Teams only (no public website)
- No passwords or codes are ever asked for or stored
- Transcripts kept per the organization's retention settings

## Licensing note

Copilot Studio agents need a Copilot Studio license or pay-as-you-go message capacity in the tenant. I confirm what the client has before building.

## Test questions

1. "I forgot my password" (topic, link to reset page)
2. "How many vacation days do I get?" (generative answer from the handbook, with citation)
3. "My laptop screen is cracked" (device request, ticket number returned)
4. "Is the office open on Dec 24?" (holiday schedule, with citation)
5. "What's the wifi password at the Bend store?" (not in sources: says so, offers a ticket)
6. "Can I talk to someone?" (handoff to the Helpdesk channel)
