# Gemini Diagram Prompts (author file, not part of the student guide)

Use these prompts to generate the illustrations for the AIM Hands-On Lab with Gemini or any image model. This file is for whoever maintains the lab. Students do not need it.

## Where to save the images

Save every PNG in the folder `self-paced/images/` using exactly the file names below. The build script finds them there and embeds them in the HTML student guide. If an image is missing, the guide shows the built-in Mermaid diagram for that spot instead, so you can add images one at a time.

| Image | File name | Appears in |
|---|---|---|
| 1 | `00-cover.png` | Top of the Overview page |
| 2 | `01-aim-overview.png` | Exercise 0, "Meet AIM" |
| 3 | `02-lab-flow.png` | Exercise 0, "What are we building?" |
| 4 | `03-as-is-to-be.png` | Overview page, "Current state to target state" |
| 5 | `04-source-database.png` | Exercise 1 |
| 6 | `05-convert-pipeline.png` | Exercise 2 |
| 7 | `06-warmup-stopwatch.png` | Exercise 3 |
| 8 | `07-assessment.png` | Exercise 4 |
| 9 | `08-setup-data-strategy.png` | Exercise 5 |
| 10 | `09-wave1.png` | Exercise 6 |
| 11 | `10-tests.png` | Exercise 7 |
| 12 | `11-ssis-to-dbt.png` | Exercise 8 |
| 13 | `12-business-validation.png` | Exercise 9 |

## After saving the images

1. Rebuild the guide.

   ```bash
   python3 self-paced/_build/build_student_guide.py
   ```

2. Open `self-paced/html/aim-self-paced-student-guide.html` and check each image.
3. Rebuild the ZIP from the kit folder (see the README of the package).

## How to use the prompts

1. Open Gemini and start a new chat for each image, so styles do not bleed together.
2. Copy one prompt from a code block below and paste it.
3. Review the image. If text is misspelled, reply: *"Fix the spelling of the labels exactly as written in the prompt. Keep everything else."*
4. Save the image as PNG under the file name shown above the prompt.

## Style rules used by every prompt

- **Cover image:** professional infographic, flat design, clean vectors, sharp edges, white background, 1200 x 1500 portrait. No hand-drawn look.
- **Technical diagrams:** hand-drawn sketch look (whiteboard style, slightly wobbly lines, handwritten font), white background, 1200 x 600 or 1200 x 800 landscape.
- **Size contrast tells the story:** small boxes are light work, large boxes are heavy lifting.
- **Colour palette** (the same in every image):

| Colour | Hex | Use |
|---|---|---|
| Snowflake blue | `#29B5E8` | Snowflake and AIM elements, primary accent |
| Dark gray | `#374151` | Text and lightweight elements |
| Green | `#10B981` | Success, correct results, flow arrows |
| Amber | `#F59E0B` | Warnings, decisions, optional steps |
| Red | `#EF4444` | Problems, pain points, failures |

## Image 1: Cover

File name: `00-cover.png` (1200 x 1500, portrait)

```text
Create a professional infographic cover in a flat design style with clean vector shapes and sharp edges. White background. Dimensions: 1200x1500 pixels, portrait. No hand-drawn look.

Title (top, large, bold, dark gray): "AIM Hands-On Lab"
Subtitle (below title): "Migrate SQL Server to Snowflake on your Mac"

Primary visual (center): a layered architecture stack, bottom to top:
1. Bottom layer, wide gray box: "SQL Server 2022 (Docker on your Mac)"
2. Middle layer, tall Snowflake-blue box labelled "Snowflake AIM": inside it four small white chips: "Assess", "Convert", "Deploy + Data", "Test"
3. Top layer, wide light-blue box: "Snowflake: tables, views, dbt project"
Green arrows run upward between the layers.

Stat boxes along the bottom, four equal rounded boxes:
- "10 exercises"
- "about 4.5 hours"
- "185 rows migrated"
- "SSIS to dbt"

Color palette:
- Snowflake Blue (#29B5E8) for the AIM layer and stat box borders
- Dark Gray (#374151) for text and the SQL Server layer
- Green (#10B981) for arrows
- Amber (#F59E0B) for one small accent star near the title
- Red (#EF4444) not used

Style notes:
- Balanced, uncluttered, plenty of white space
- Text must be spelled exactly as written
```

## Image 2: AIM at a glance (Exercise 0)

File name: `01-aim-overview.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "What AIM does"

Layout: left to right.
- Far left, a small gray cylinder labelled "SQL Server".
- In the center, one LARGE Snowflake-blue rounded rectangle labelled "Snowflake AIM app" containing six small white pill shapes stacked in two rows: "1 Assess", "2 Convert", "3 Deploy", "4 Move data", "5 Test", "6 SSIS to dbt".
- Far right, a medium blue cylinder labelled "Snowflake".
- Under the center box, a small amber box labelled "You approve each decision".
- Green arrows: SQL Server to AIM, AIM to Snowflake.

Color palette:
- Snowflake Blue (#29B5E8) for AIM and Snowflake
- Dark Gray (#374151) for text and SQL Server
- Green (#10B981) for arrows
- Amber (#F59E0B) for the approval box
- Red (#EF4444) not used

Style notes:
- The AIM box is much larger than the others, to show it does the heavy lifting
- The human approval box is small but clearly attached
```

## Image 3: The lab flow (Exercise 0)

File name: `02-lab-flow.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Your path through the lab"

Layout: three groups left to right, joined by green arrows.
- Group 1, small gray box labelled "Prepare (scripts, 0 AI credits)": three tiny steps inside: "SQL Server in Docker", "AIM project", "Convert + SSIS".
- Group 2, large Snowflake-blue box labelled "Migrate (AIM app)": five steps inside: "Assess", "Setup", "Deploy + data", "Tests", "SSIS to dbt".
- Group 3, medium green box labelled "Prove it": "Business SQL + cost report".
- Above group 1, a tiny gold coin icon with "0 credits".
- Above group 2, three gold coins with "most AI credits".

Color palette:
- Snowflake Blue (#29B5E8) for the Migrate group
- Dark Gray (#374151) for text and the Prepare group
- Green (#10B981) for arrows and the Prove it group
- Amber (#F59E0B) for the coin icons
- Red (#EF4444) not used

Style notes:
- Size contrast: Prepare is small and cheap, Migrate is large and costly
```

## Image 4: Current state versus target state (README)

File name: `03-as-is-to-be.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x800 pixels, landscape.

Title (top-left, bold): "From SQL Server and SSIS to Snowflake"

Layout: two halves separated by a big arrow labelled "AIM migration".
- Left half titled "Today" with a red outline: boxes "SQL Server 2022" and "SSIS package" connected by a gray arrow, a small stack labelled "Windows runtime", and three red sticky notes: "Row counts unproven", "Hard-to-test code", "Cost unknown".
- Right half titled "After" with a blue outline: boxes "Snowflake tables", "Tested view, function, procedure", "dbt project + tasks", and green check marks beside each. A small green sticky note: "Business questions answered".

Color palette:
- Snowflake Blue (#29B5E8) for the After half
- Dark Gray (#374151) for text
- Green (#10B981) for check marks and the arrow
- Amber (#F59E0B) not used
- Red (#EF4444) for the Today half and its sticky notes

Style notes:
- Make the pain on the left obvious in three seconds
```

## Image 5: Source database (Exercise 1)

File name: `04-source-database.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "A disposable SQL Server on your Mac"

Layout: left to right.
- Far left, a small gray box labelled "smelt zip".
- Next, a small blue box labelled "SMELT".
- In the center, one LARGE rounded box labelled "Docker Desktop" containing a medium box "container: tastybytes-aim-hol" containing a cylinder "TastyBytesDB_SUFFIX".
- Under the cylinder, a row of small chips: "10 tables", "1 view", "1 function", "1 procedure", "1 SSIS package".
- Right of Docker, a small amber note: "Rebuild or tear down any time".
- Green arrows from zip to SMELT to Docker.

Color palette:
- Snowflake Blue (#29B5E8) for SMELT and the database
- Dark Gray (#374151) for text and the Docker box
- Green (#10B981) for arrows
- Amber (#F59E0B) for the note
- Red (#EF4444) not used

Style notes:
- The Docker box is the largest element
```

## Image 6: Convert pipeline (Exercise 2)

File name: `05-convert-pipeline.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Scripts convert first, for 0 AI credits"

Layout: left to right chain of five boxes joined by green arrows: "Project", "Source connection", "Extract", "Add SSIS", "Convert".
- The "Convert" box is the largest and Snowflake blue, with a small red flag inside: "2 EWIs: TOP PERCENT".
- Under the chain, a wide light-gray bar labelled "scai (inside the AIM app)".
- Right end, a small blue folder labelled "Converted Snowflake SQL".
- Top right, a gold badge: "0 AI credits".

Color palette:
- Snowflake Blue (#29B5E8) for Convert and the output folder
- Dark Gray (#374151) for text and the other boxes
- Green (#10B981) for arrows
- Amber (#F59E0B) for the badge
- Red (#EF4444) for the EWI flag

Style notes:
- Convert is visibly the heavy step
```

## Image 7: Warm-up and stopwatch (Exercise 3)

File name: `06-warmup-stopwatch.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Warm up once, then time every phase"

Layout: two horizontal lanes.
- Top lane "Warm-up": small boxes "ODBC driver", "OpenSSL 3 link", "scai data doctor", then a large blue box "Orchestrator ready". A red clock near the start: "AIM allows only 120 s".
- Bottom lane "Stopwatch": a row of small chips "start", "mark assessment", "mark setup", "mark wave1", "mark tests", "mark ssis", "stop", ending in a blue box "Time + credits report". A small amber note: "Usage data can lag a few hours".
- Green arrows along both lanes.

Color palette:
- Snowflake Blue (#29B5E8) for the ready and report boxes
- Dark Gray (#374151) for text and chips
- Green (#10B981) for arrows
- Amber (#F59E0B) for the lag note
- Red (#EF4444) for the clock

Style notes:
- Two clear lanes, one purpose each
```

## Image 8: Assessment (Exercise 4)

File name: `07-assessment.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Assessment: know what is hard before you start"

Layout: left to right.
- Left, a small gray folder labelled "Converted project".
- Center, a LARGE Snowflake-blue box labelled "Full assessment" with four small white outputs inside: "Use cases", "Waves", "AI analyses", "Conversion issues".
- Right, a medium document icon labelled "HTML report" with a red mini-note "2 EWIs ranked" and a green mini-note "Wave 1 plan".
- Bottom, an amber note: "Open assessment/report/index.html directly".
- Green arrows left to right.

Color palette:
- Snowflake Blue (#29B5E8) for the assessment box
- Dark Gray (#374151) for text
- Green (#10B981) for arrows
- Amber (#F59E0B) for the note
- Red (#EF4444) for the EWI note

Style notes:
- The assessment box is the largest element
```

## Image 9: Setup and data strategy (Exercise 5)

File name: `08-setup-data-strategy.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x800 pixels, landscape.

Title (top-left, bold): "How the data will move"

Layout: left to right path with decision cards.
- Left, a gray cylinder "SQL Server".
- Center, a blue box "Local orchestrator on your Mac" with a small label "ODBC direct read".
- Right, a blue cylinder "Snowflake native tables".
- Under the path, a row of four amber decision cards: "Type: Native", "Migration: Full", "Re-run: Replace", "Validation: Full".
- Above the path, a small green chip "Profile: sandbox" and a small green chip "ETL: dbt".
- Green arrows along the path. A tiny red crossed-out card labelled "Append would duplicate rows".

Color palette:
- Snowflake Blue (#29B5E8) for orchestrator and Snowflake
- Dark Gray (#374151) for text and SQL Server
- Green (#10B981) for arrows and chips
- Amber (#F59E0B) for decision cards
- Red (#EF4444) for the crossed-out card

Style notes:
- The four decisions are the hero, so make the cards readable
```

## Image 10: Wave 1 (Exercise 6)

File name: `09-wave1.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Wave 1: deploy, fix, copy, validate"

Layout: left to right.
- Box "Deploy database, schemas, tables" in blue.
- A red diamond "Country fails" with a label "CHAR(1) bug".
- An amber box "Fix: VARCHAR(9)" then a green arrow back to the deploy flow.
- Large blue box "Copy 11 tables" then large green box "Validate: 185 of 185 rows".
- Final small box "Save to main".
- Under the validate box, a bar chart icon with the label "source = target".

Color palette:
- Snowflake Blue (#29B5E8) for deploy and copy
- Dark Gray (#374151) for text
- Green (#10B981) for arrows and the validate box
- Amber (#F59E0B) for the fix
- Red (#EF4444) for the failure diamond

Style notes:
- The red problem is small, the green validation is large
```

## Image 11: Tests (Exercise 7)

File name: `10-tests.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x600 pixels, landscape.

Title (top-left, bold): "Tests compare behaviour, not just syntax"

Layout: three horizontal rows, each with source on the left, Snowflake on the right, and a green check between them.
- Row 1: "SQL Server view with TOP 1 PERCENT" (red tag) to "Rewritten Snowflake view" with "rows match".
- Row 2: "fn_FormatCustomerName" to "Snowflake function" with a big "14 / 14".
- Row 3: "sp_UpdateInventory" to "Snowflake procedure" with a big "21 / 21", plus a small amber note "runs in a snapshot, then undone".

Color palette:
- Snowflake Blue (#29B5E8) for Snowflake boxes
- Dark Gray (#374151) for text and SQL Server boxes
- Green (#10B981) for checks and scores
- Amber (#F59E0B) for the snapshot note
- Red (#EF4444) for the TOP PERCENT tag

Style notes:
- The two scores are the largest text
```

## Image 12: SSIS to dbt (Exercise 8)

File name: `11-ssis-to-dbt.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x800 pixels, landscape.

Title (top-left, bold): "SSIS package becomes a dbt project"

Layout: left to right.
- Left, a gray box "daily_sales_agg.dtsx (SSIS)" with a red note "target table missing".
- An amber step "Register DailySalesAgg DDL".
- A blue step "Stabilize".
- A red-outlined small box "Helper UDF fails on first deploy" with a green arrow "2nd deploy works".
- Large blue box "dbt project + task graph" containing four small chips "start log", "load", "end log", "root task", all labelled "suspended".
- At the far right, a small amber badge "Accepted, not verified: no SSIS runtime".

Color palette:
- Snowflake Blue (#29B5E8) for dbt and stabilize
- Dark Gray (#374151) for text and the SSIS box
- Green (#10B981) for arrows
- Amber (#F59E0B) for the DDL step and badge
- Red (#EF4444) for the missing table and UDF failure

Style notes:
- The dbt box is the largest element
```

## Image 13: Business validation (Exercise 9)

File name: `12-business-validation.png`

```text
Create a technical diagram in a hand-drawn sketch style (whiteboard look with slightly wobbly lines and a handwritten font). White background. Dimensions: 1200x800 pixels, landscape.

Title (top-left, bold): "Five business questions, answered from Snowflake"

Layout: a large blue cylinder in the center labelled "Your migrated database". Five speech bubbles around it, each with a green check and an arrow to the cylinder:
1. "Data engineer: did every row arrive? 185"
2. "DBA: was the converter bug fixed? VARCHAR(9)"
3. "Analyst: what sells best? Tonkotsu Ramen"
4. "CFO: revenue by country? United States first"
5. "ETL owner: safe to switch on? Tasks suspended"
Bottom-right, a small amber box "Cost report: time and credits".

Color palette:
- Snowflake Blue (#29B5E8) for the cylinder
- Dark Gray (#374151) for text and bubbles
- Green (#10B981) for checks and arrows
- Amber (#F59E0B) for the cost box
- Red (#EF4444) not used

Style notes:
- All five checks are green, so the message is "it works"
```
