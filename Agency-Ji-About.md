![Agency Ji logo](Agency-Ji-logo.png)

# Agency Ji

**Travel Agency Management System**

Manages enquiries, quotations, tour and ticket bookings, suppliers and payments of a travel agency.

Agency Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: enquiries, quotes, bookings, suppliers, payments, users and reports. |
| **Agency Owner / Manager** | All data, margins, refunds and reports. |
| **Travel Consultant** | Enquiries, quotes, bookings and travellers. |
| **Accounts** | Customer receipts, supplier payables and reports. |
| **Operations** | Travellers, documents, vouchers and tour execution. |

---

## What you can manage

Agency Ji has 8 main areas:

- **Enquiries and leads**
- **Quotations and itineraries**
- **Bookings**
- **Suppliers**
- **Customer receipts**
- **Supplier payables**
- **Travellers and documents**
- **Tour operations**

### Enquiries and leads

**You record:** Customer, Mobile, Destination, Travel from, Travel to, Travellers, Budget, Follow-up date, Status, Notes.
- **Status:** New / Quoted / Booked / Lost
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** quotations, on the same screen.
- **One-tap action:** “Lost”. Available to: Organisation Admin, Agency Owner / Manager, Travel Consultant.

### Quotations and itineraries

**You record:** Enquiry, Version, Day-wise itinerary, Inclusions, Price, Valid until, Status.
- **Status:** Draft / Sent / Accepted / Rejected / Expired
- **Linked to:** enquiry, so you pick them from a list instead of retyping.
- **Numbered automatically:** QTE-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Send”, “Accepted”, “Rejected”. Available to: Organisation Admin, Agency Owner / Manager, Travel Consultant.

### Bookings

**You record:** Customer, Mobile, Booking type, Destination, Travel date, Return date, Travellers, Supplier, Supplier booking reference (PNR / voucher), Selling price, Cost (supplier), Margin, Received so far, Balance, Status, Notes.
- **Booking type:** Flight ticket / Hotel / Tour package / Visa / Transport / Other
- **Status:** Confirmed / Ticketed / Completed / Cancelled
- **Linked to:** supplier, so you pick them from a list instead of retyping.
- **Numbered automatically:** TRV-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** receipts, supplier payables, travellers and documents, tour operations, on the same screen.
- **One-tap actions:** “Ticketed / vouchers issued”, “Completed”. Available to: Organisation Admin, Agency Owner / Manager, Travel Consultant, Operations.
- **One-tap action:** “Cancel”. Available to: Organisation Admin, Agency Owner / Manager.

### Suppliers

**You record:** Supplier, Type, Contact person, Phone, Commission %, Payable now.
- **Type:** Airline / Hotel / Transport / Tour operator / Visa agent / Other
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** payables, bookings, on the same screen.

### Customer receipts

**You record:** Booking, Type, Amount, Payment mode, Date, Notes.
- **Type:** Advance / Part payment / Final payment / Refund
- **Payment mode:** Cash / UPI / Card / Bank transfer / Cheque
- **Linked to:** booking, so you pick them from a list instead of retyping.
- **Numbered automatically:** RCT-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Supplier payables

**You record:** Booking, Supplier, Amount, Due date, Paid on, Status.
- **Status:** Due / Paid
- **Linked to:** booking, supplier, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Pay”. Available to: Organisation Admin, Agency Owner / Manager, Accounts.

### Travellers and documents

**You record:** Booking, Name (as on passport), Passport number, Passport expiry, Visa number, Visa expiry, Ticket / voucher no.
- **Linked to:** booking, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Tour operations

**You record:** Booking, Guide, Vehicle, Daily plan, Feedback rating (1-5), Customer feedback.
- **Linked to:** booking, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Highlights

Beyond simple record keeping, Agency Ji includes:

- Enquiries with follow-up.
- Numbered quotation versions with validity (accepting books the enquiry).
- Bookings with margin and balance.
- Customer receipts.
- Supplier payables with due dates.
- Travellers with passport / visa expiry checks.
- Tour operations and feedback.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Overdue / expired. Payment overdue, quote expired or passport and visa expired.
- 🟠 **Orange**: Due soon. Travel date, payment or document expiry within the alert period.
- 🟢 **Green**: Confirmed. Booked and paid.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **7 ready-made reports:**

  - Bookings and margin
  - Customer balances
  - Supplier payables
  - Receipts
  - Enquiry pipeline
  - Passport and visa expiry
  - Tour feedback

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Agency Owner / Manager | Travel Consultant | Accounts | Operations |
|---|---|---|---|---|---|
| Enquiries and leads | Edit | Edit | Edit | View | View |
| Quotations and itineraries | Edit | Edit | Edit | View | View |
| Bookings | Edit | Edit | Edit | View | View |
| Suppliers | Edit | Edit | Edit | Edit | View |
| Customer receipts | Edit | Edit | Edit | Edit | – |
| Supplier payables | Edit | Edit | – | Edit | – |
| Travellers and documents | Edit | Edit | Edit | – | Edit |
| Tour operations | Edit | Edit | Edit | – | Edit |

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

---

## Frequently asked questions

**Do we need internet to use Agency Ji?**  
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
