# GIU Germany Connect — database design

**Status: work in progress.** This is a multi-milestone university database project,
delivered one milestone at a time. Milestones 1 and 2 (design, then SQL
implementation) are complete and in this repository; the application layer follows.

Databases coursework, GIU — Informatics & Computer Science, Winter 2026. Built with a
five-person team (Team 14).

---

## The system

GIU Germany Connect is a portal for managing the university's academic cooperation with
German partner institutions — partner agreements, bachelor thesis opportunities abroad,
student exchanges and double degrees, workshops and short programs, visiting-professor
programs, and joint research. The brief is to replace the emails and scattered
spreadsheets these are currently tracked in with a single database.

The design has to support four kinds of user with different scopes of access — students,
GIU academics acting as supervisors and coordinators, partner professors, and company
representatives — and enforce the rules that keep selection fair, including capacity
limits on every opportunity and a one-accepted-thesis-per-student constraint.

## Milestone 1 — conceptual and logical design

| File | What it is |
|---|---|
| [`milestone-1/EERD.pdf`](milestone-1/EERD.pdf) | The enhanced entity-relationship diagram |
| [`milestone-1/EERD.drawio`](milestone-1/EERD.drawio) | Editable diagram source (draw.io / diagrams.net) |
| [`milestone-1/relational-schema.pdf`](milestone-1/relational-schema.pdf) | The schema mapped to relations |
| [`milestone-1/relational-schema.docx`](milestone-1/relational-schema.docx) | Same, editable |

The EERD maps to **63 relations** with **96 foreign-key references**. Notation in the
schema document: `[U]` marks a unique constraint, `→` marks a foreign key, and the first
attributes listed are the primary key.

### Design decisions worth pointing at

**Specialization hierarchies.** `Person` is the supertype for `Student`,
`GIUAcademic`, `PartnerProfessor` and `CompanyRepresentative`, each subtype holding only
the attributes that apply to it and sharing the parent's key. `University` likewise
specializes into `GIU` and `PartnerUniversity`, and `CooperationAgreement` into
`MobilityAgreement`, `ResearchAgreement` and `GeneralMoU`.

**Opportunity as a shared supertype.** Thesis topics, short programs and mobility
programs are different things with different attributes but share an application
lifecycle, so `Opportunity` holds the common fields — dates, capacity, status, location
mode — and `ThesisTopic`, `ShortProgram` and `MobilityProgram` extend it.

**Application → Participation.** Applying and actually going are separate states, so
`Participation` is a distinct relation keyed to a single accepted application, which then
specializes into `Mobility` and `ProgramParticipation`. Credit transfer hangs off
`Mobility` as `CourseEquivalency`, mapping a host course onto a GIU course with its own
approval status.

**Multivalued attributes as their own relations.** Language requirements, relevant
dates, eligible programs, required skills, research interests, funding eligibility
conditions and the rest each become a separate relation rather than a repeating column,
keeping the design in normal form.

## Milestone 2 — SQL implementation

T-SQL (SQL Server). Run the scripts in this order:

| File | What it does |
|---|---|
| [`milestone-2/Tables.sql`](milestone-2/Tables.sql) | Schema — 66 tables, with foreign keys, unique and check constraints |
| [`milestone-2/Insertions.sql`](milestone-2/Insertions.sql) | Sample data across every table |
| [`milestone-2/Procedures.sql`](milestone-2/Procedures.sql) | 82 stored procedures and 49 table-valued functions |
| [`milestone-2/Executions.sql`](milestone-2/Executions.sql) | Driver script exercising the procedures end to end |

`Tables.sql` drops in reverse dependency order before creating, so it re-runs cleanly
against an existing database.

The procedures cover the full workflow the design was built for: registering the four
person types, publishing opportunities, applying and uploading documents, scheduling
interviews, converting an accepted application into a participation, recording mobilities
and course equivalencies, planning professor visits with agenda items, and tracking
research projects, funding and outputs. Reporting functions sit alongside them for the
coordinator and management dashboards.

All sample data is fictional — the email addresses use reserved `.example` domains.

### My contribution

The milestone was split across the five of us by user story. Mine were 4.1–4.6,
4.8–4.16, 5.1–5.4, 5.7, 5.8 and 7.1–7.5.

## Still to come

The application layer on top of the database. This README gets updated more is added to the project.
