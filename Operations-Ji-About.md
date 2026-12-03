![Operations Ji logo](Operations-Ji-logo.png)

# Operations Ji

**Operations Management System**

Plans and monitors day-to-day operations: work orders, resources, shifts, quality and issues.

Operations Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: all records, users, settings and reports. |
| **Operations Head** | All data, targets and reports. |
| **Supervisor** | Jobs, resources, logs and issues. |
| **Operator / Staff** | Own jobs, logs and issues. |
| **Quality Officer** | Inspections and corrective actions. |
| **Viewer / Auditor** | Read-only: every record and the reports; cannot change anything. |

---

## What you can manage

Operations Ji has 5 main areas:

- **Work orders and jobs**
- **Resources and shifts**
- **Daily operations log**
- **Quality and inspection**
- **Issues and escalations**

### Work orders and jobs

**You record:** Title, Location, Owner, Priority, Due date, Status, Notes.
- **Priority:** Low / Normal / High / Critical
- **Status:** New / In progress / On hold / Done / Cancelled
- **Numbered automatically:** JOB-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Start”, “Done”.
- **One-tap action:** “Hold”. Available to: Organisation Admin, Operations Head, Supervisor.

### Resources and shifts

**You record:** Name, Kind, Shift, Available, Note.
- **Kind:** Person / Machine / Vehicle / Tool
- **Shift:** Morning / Evening / Night / General
- **Available:** Yes / No

### Daily operations log

**You record:** Log date, Shift, Output, Target, Downtime (minutes), Incidents, Handover, Efficiency %.
- **Shift:** Morning / Evening / Night / General
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Quality and inspection

**You record:** Checklist, Insp date, Finding, Action, Status.
- **Status:** Open / Closed
- **One-tap action:** “Close”. Available to: Organisation Admin, Operations Head, Quality Officer.

### Issues and escalations

**You record:** Issue, Raised, Severity, Owner, Resolution, Status.
- **Severity:** Low / Medium / High / Critical
- **Status:** Open / Escalated / Resolved
- **Numbered automatically:** ISS-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Escalate”.
- **One-tap action:** “Resolve”. Available to: Organisation Admin, Operations Head, Supervisor, Quality Officer.

### Smart behaviour

- One-tap action buttons on records (such as Approve, Renew or Resolve), shown for each area above.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Overdue / critical. Job past due date or critical issue open.
- 🟠 **Orange**: Due soon. Due within the alert period.
- 🟢 **Green**: On plan. On schedule.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **12 ready-made reports:**

  - Work orders and jobs
  - Work orders and jobs by status
  - Work orders and jobs by priority
  - Overdue work orders and jobs
  - Resources and shifts
  - Daily operations log
  - Overdue daily operations log
  - Quality and inspection
  - Quality and inspection by status
  - Issues and escalations
  - Issues and escalations by status
  - Overdue issues and escalations

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Operations Head | Supervisor | Operator / Staff | Quality Officer | Viewer / Auditor |
|---|---|---|---|---|---|---|
| Work orders and jobs | Edit | Edit | Edit | Edit | View | View |
| Resources and shifts | Edit | Edit | Edit | View | View | View |
| Daily operations log | Edit | Edit | Edit | Edit | View | View |
| Quality and inspection | Edit | Edit | Edit | View | Edit | View |
| Issues and escalations | Edit | Edit | Edit | Edit | Edit | View |

People can be assigned to specific branches, and then see only the records of the branches they belong to. This is checked on the device **and again** in the organisation's shared sheet, so hiding a screen is never the only protection.

---

## Works without internet

Every phone and PC keeps its own copy of your data. You can add and change records anywhere, with or without a connection. When the internet is available, the app shares changes with your organisation's **own Google Sheet**, which holds the shared copy. There is no other server and no subscription server to depend on.

If two people change the same record at the same time, the app shows both versions **side by side** and lets you choose which to keep. Nothing is overwritten silently.

---

## Signing in (no passwords to remember)

1. **The administrator sets up the organisation once.** Choose *I am the admin*, enter your mobile number, name and organisation name, and connect the organisation's own Google Sheet by pasting a small script (an in-app guide walks you through it, with a *Copy script* button). The organisation is created and an **invite code** is shown.
2. **Each team member asks for access.** Choose *I am a user*, enter your mobile number, name and the invite code, and tap *Request access*.
3. **The administrator approves** the request under *Users & roles* and gives the person one or more roles.
4. From then on the app **opens straight in**. Each approved device keeps its own secret key; the shared sheet stores only a fingerprint of it.

The administrator can approve or reject requests, change roles, disable a person who has left, sign everyone out of every device, and recover the organisation on a new phone or PC with the admin key.

---

## Backup, history and your data

- **Password-protected backups:** create an encrypted backup of everything on your device, store it wherever you like, and check that it can be restored.
- **Change history:** an audit log records who changed what, and when.
- **Your own logo and organisation name:** the administrator can set them in the app.
- **Your data is yours:** it lives on your devices and in your own Google Sheet.

---

## Where things stand today

The **Android app** and the **Windows app** are both built (27 Nov 2026) and have passed our automated checks of the screens, forms, reports and business rules, and of the permission rules in the shared sheet.

**What this means for you**

- The Android app is a ready-to-install file and the Windows app is a ready-to-run folder. Neither is in the Google Play Store or the Microsoft Store yet.
- We have not yet tried them on real devices in the field. If you would like to pilot it with your team, contact us.

**Not included yet**

- Push notifications
- Photo / file upload (links only)
- Configurable alert periods
- Print layouts

---

## Frequently asked questions

**Do we need internet to use Operations Ji?**  
No. Everything works offline. Internet is only needed to share changes between devices.

**Where is our data stored?**  
On each device, and in a Google Sheet that belongs to your organisation. We do not keep your data on our servers.

**Can several people use it at once?**  
Yes. Each person is approved by the administrator and given a role. Changes are shared when devices connect.

**What if someone leaves the organisation?**  
The administrator disables the account, and can sign that person out of every device.

**We have more than one branch. Can each see its own records?**  
Yes. Assign people to a branch and they see only that branch's records.

**Can I take my data out?**  
Yes. Every report can be downloaded as Excel, PDF or CSV, and encrypted backups can be created at any time.

**Is there an iPhone version?**  
Not yet. Today there are Android and Windows apps.
