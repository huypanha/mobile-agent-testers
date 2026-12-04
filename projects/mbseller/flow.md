# Mission: MB SELLER

Read `AGENT_BRIEF.md` first and follow its tools, rules, screenshot budget, and final report. This file only changes what you try to do.

MB SELLER is a shop app for selling, stock, and invoices. The screens ship in English and Khmer. Phnom Penh is the home market.

## Sign in

Use username `admincheck` and password `Admin@123` on both connections. Do not try any other account.

There are two API connections, MB and BC. The same user works on both, but each connection has its own branch list and its own areas. A branch or area from one connection is not valid on the other.

1. Look at the database icon at the top of the login screen. Its tooltip says "Use MB Database" or "Use BC Database". That is the connection you would switch to, not the one you are on. Leave it as it is for the first sign-in.
2. Type `admincheck` in the user name field. Then tap the password field so the user name field loses focus, and wait. The branch field ("Select a branch") appears only after that check finishes.
3. Open the branch list that just loaded for this connection. Choose the first branch. Do not type a name that is not in the list. MB and BC return different branches, so there is no shared database name to look for.
4. If an area field appears ("Select an area"), open it and choose the first area. One area is selected for you and the field stays hidden.
5. Type `Admin@123` and sign in. You should land on the dashboard. Its modules include File, Administration, Tools & Utilities, Purchase, Inventories, Sale Procedures, Restaurant, Accounting, Reports, Services, and Clothing.

A missing branch or area blocks sign-in with a popup. Pick one from the list that is on screen, then try again. If the first sign-in fails, try the password once more and then report the exact message. Do not invent another password.

Sophea, and only Sophea, also checks the other connection after the first sign-in works: sign out, tap the database icon, confirm "Do you really want to use database MB?" or "Do you really want to use database BC?", then repeat steps 2 to 5. The branch list will be different. Choose the first branch on that connection, then the first area if the field is shown. The same username and password still work. Other personas stay on the connection where they signed in.

## What to exercise

Do your persona's `goal` in `personas.json`. When that goal is a sale or an invoice and you are signed in:

1. Open Sale Procedures and start one simple cash sale. Use a small quantity and a normal price. Do not take a real payment and do not send a document to a customer.
2. Open an existing invoice or the invoice list and read the amounts.
3. Open Inventories and look at one product list, including the empty or search state.

Also look at Khmer and English on the same screen, cut-off money amounts, and buttons hidden by the keyboard.

## Out of scope

- Posting accounting entries, changing user rights, deleting products, or printing to a real printer.
- Bank transfer, QR payment, and any screen that would move money.
- Languages other than English and Khmer. Missing Japanese or French is not a bug. Cut-off or mixed Khmer and English is a bug.

## Test data

Never use a real email or a real phone number. If a field needs one, use `success+<persona>@simulator.amazonses.com` and `012000000`.
