# Intranet site plan

Sample by Rozie Built (roziebuilt.com). Made-up company: Cedar Ridge Supply Co., about 80 staff across a warehouse, two stores and an office.

## Structure

- **Intranet home** (communication site, set as the hub and the organization's home site)
  - **HR** (communication site): policies, benefits, forms, onboarding
  - **Operations** (team site): warehouse procedures, safety, trackers
  - **Stores** (team site): store schedules, merchandising guides
  - **IT help** (communication site): how-to guides, request forms
- Each department site joins the hub, so it shares the top menu, theme and search.

## Top menu (hub navigation)

| Menu | Links |
|------|-------|
| Home | Intranet home |
| News | All news |
| Departments | HR, Operations, Stores, IT help, Finance |
| Policies | Handbook, Safety, IT use, Expenses |
| Tools | Time off request, Purchase request, Project tracker, Staff directory |
| Help | IT help, Ask HR, Facilities request |

## Home page layout (web parts)

1. **Hero**: top 5 news stories, set to "Tiles" layout
2. **Quick links**: tools staff use daily, with audience targeting (warehouse staff see safety links first)
3. **News**: from the hub and all department sites
4. **Events**: company calendar, next 30 days
5. **People**: leadership and key contacts
6. **Highlighted content**: newest policy updates from the Policies library
7. **Text + button**: "Need help?" to the IT help site

## Audiences (Microsoft 365 groups or security groups)

| Audience | Who | Sees first |
|----------|-----|------------|
| Everyone | All staff | Company news, HR, policies |
| Warehouse | Warehouse and drivers | Safety, shift schedule, equipment issues |
| Office | Office and store managers | Purchase requests, finance, reports |

Audience targeting is turned on per web part (Quick links, News, Highlighted content) and per navigation link.

## Permissions

| Group | Access |
|-------|--------|
| Intranet Owners | Comms lead and IT (2 to 3 people) |
| Intranet Members | Department editors who publish news |
| Intranet Visitors | Everyone except external users |

Department sites keep their own owners. External sharing is off for the intranet.

## Content rules

- News posts: owned by department editors, reviewed by the comms lead
- Policies: one library with a Policy area column and a Review date; a monthly reminder for overdue reviews
- File names: no dates or "final" in names; versioning keeps history

## Launch checklist

1. Build sites, menu, theme and pages
2. Move the first 20 most-used documents and links
3. Two department editors publish a news post each
4. Test on a phone (SharePoint app) and in Teams (pin the intranet as a Viva Connections or website tab)
5. Announce with a one-page "where to find things" guide
