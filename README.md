# GIU Germany Connect — database design

**Status: work in progress.** This is a multi-milestone university database project,
delivered one milestone at a time. Milestone 1 (conceptual and logical design) is
complete and in this repository; implementation milestones follow.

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

## Still to come

Later milestones cover the SQL implementation — DDL, constraints, queries, stored
procedures — and the application layer on top. This README gets updated as those land.
