DROP TABLE IF EXISTS dbo.Project_Targets_Fund;
DROP TABLE IF EXISTS dbo.Research_Output;
DROP TABLE IF EXISTS dbo.PP_Participates;
DROP TABLE IF EXISTS dbo.GIU_Participates;
DROP TABLE IF EXISTS dbo.Project_Area;
DROP TABLE IF EXISTS dbo.Project_Deadline;
DROP TABLE IF EXISTS dbo.Research_Project;
DROP TABLE IF EXISTS dbo.Agenda_Item;
DROP TABLE IF EXISTS dbo.Visit_Outcome;
DROP TABLE IF EXISTS dbo.Professor_Visit;
DROP TABLE IF EXISTS dbo.Fund_Supports_Mobility;
DROP TABLE IF EXISTS dbo.Course_Equivalency;
DROP TABLE IF EXISTS dbo.Program_Participation;
DROP TABLE IF EXISTS dbo.Mobility;
DROP TABLE IF EXISTS dbo.Participation;
DROP TABLE IF EXISTS dbo.Conducts_Interview;
DROP TABLE IF EXISTS dbo.Interview;
DROP TABLE IF EXISTS dbo.Application_Document;
DROP TABLE IF EXISTS dbo.Application;
DROP TABLE IF EXISTS dbo.Mobility_Program;
DROP TABLE IF EXISTS dbo.Short_Program;
DROP TABLE IF EXISTS dbo.Thesis_Area;
DROP TABLE IF EXISTS dbo.Thesis_Topic;
DROP TABLE IF EXISTS dbo.Opp_Skill;
DROP TABLE IF EXISTS dbo.Opp_Prereq_Course;
DROP TABLE IF EXISTS dbo.Opp_Eligible_Program;
DROP TABLE IF EXISTS dbo.Opp_Field;
DROP TABLE IF EXISTS dbo.Opp_Relevant_Date;
DROP TABLE IF EXISTS dbo.Opp_Language_Req;
DROP TABLE IF EXISTS dbo.Opportunity;
DROP TABLE IF EXISTS dbo.General_MoU;
DROP TABLE IF EXISTS dbo.Res_Agr_Area;
DROP TABLE IF EXISTS dbo.Research_Agreement;
DROP TABLE IF EXISTS dbo.Mob_Agr_Program;
DROP TABLE IF EXISTS dbo.Mob_Agr_Semester;
DROP TABLE IF EXISTS dbo.Mobility_Agreement;
DROP TABLE IF EXISTS dbo.Cooperation_Agreement;
DROP TABLE IF EXISTS dbo.Funding_Opportunity;
DROP TABLE IF EXISTS dbo.Notification;
DROP TABLE IF EXISTS dbo.Interviewer;
DROP TABLE IF EXISTS dbo.Topic_Provider;
DROP TABLE IF EXISTS dbo.Company_Rep;
DROP TABLE IF EXISTS dbo.PP_Interest;
DROP TABLE IF EXISTS dbo.Partner_Professor;
DROP TABLE IF EXISTS dbo.GIU_Interest;
DROP TABLE IF EXISTS dbo.GIU_Academic;
DROP TABLE IF EXISTS dbo.Student_Skill;
DROP TABLE IF EXISTS dbo.Completed_Course;
DROP TABLE IF EXISTS dbo.Student_Interest;
DROP TABLE IF EXISTS dbo.Student;
DROP TABLE IF EXISTS dbo.Partner_Program_Field;
DROP TABLE IF EXISTS dbo.Partner_Program;
DROP TABLE IF EXISTS dbo.Partner_Department;
DROP TABLE IF EXISTS dbo.Partner_University;
DROP TABLE IF EXISTS dbo.GIU;
DROP TABLE IF EXISTS dbo.University;
DROP TABLE IF EXISTS dbo.Program_Field;
DROP TABLE IF EXISTS dbo.Skill;
DROP TABLE IF EXISTS dbo.Research_Area;
DROP TABLE IF EXISTS dbo.Field;
DROP TABLE IF EXISTS dbo.Prerequisite;
DROP TABLE IF EXISTS dbo.Course;
DROP TABLE IF EXISTS dbo.Program;
DROP TABLE IF EXISTS dbo.Department;
DROP TABLE IF EXISTS dbo.Faculty;
DROP TABLE IF EXISTS dbo.Person;
GO

CREATE TABLE dbo.Person (
    person_id       INT IDENTITY(1,1) NOT NULL,
    full_name       VARCHAR(150)      NOT NULL,
    email           VARCHAR(150)      NOT NULL,
    phone           VARCHAR(30)       NULL,
    account_status  VARCHAR(20)       NOT NULL CONSTRAINT DF_Person_status DEFAULT ('Active'),
    CONSTRAINT PK_Person        PRIMARY KEY (person_id),
    CONSTRAINT UQ_Person_email  UNIQUE (email),
    CONSTRAINT CK_Person_status CHECK (account_status IN ('Active','Inactive','Suspended'))
);
GO

CREATE TABLE dbo.Faculty (
    faculty_id  INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(150)      NOT NULL,
    description VARCHAR(500)      NULL,
    CONSTRAINT PK_Faculty PRIMARY KEY (faculty_id)
);
GO

CREATE TABLE dbo.Department (
    dept_id     INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(150)      NOT NULL,
    description VARCHAR(500)      NULL,
    faculty_id  INT               NOT NULL,
    CONSTRAINT PK_Department         PRIMARY KEY (dept_id),
    CONSTRAINT FK_Department_Faculty FOREIGN KEY (faculty_id) REFERENCES dbo.Faculty(faculty_id)
);
GO

CREATE TABLE dbo.Program (
    program_id          INT IDENTITY(1,1) NOT NULL,
    name                VARCHAR(150)      NOT NULL,
    degree_level        VARCHAR(30)       NULL,
    total_credit_hours  INT               NULL,
    description         VARCHAR(500)      NULL,
    dept_id             INT               NOT NULL,
    CONSTRAINT PK_Program       PRIMARY KEY (program_id),
    CONSTRAINT FK_Program_Dept  FOREIGN KEY (dept_id) REFERENCES dbo.Department(dept_id),
    CONSTRAINT CK_Program_hours CHECK (total_credit_hours IS NULL OR total_credit_hours > 0)
);
GO

CREATE TABLE dbo.Course (
    course_id    INT IDENTITY(1,1) NOT NULL,
    code         VARCHAR(20)       NOT NULL,
    title        VARCHAR(150)      NOT NULL,
    credit_hours INT               NULL,
    [level]      INT               NULL,
    program_id   INT               NOT NULL,
    CONSTRAINT PK_Course         PRIMARY KEY (course_id),
    CONSTRAINT UQ_Course_code    UNIQUE (code),
    CONSTRAINT FK_Course_Program FOREIGN KEY (program_id) REFERENCES dbo.Program(program_id),
    CONSTRAINT CK_Course_hours   CHECK (credit_hours IS NULL OR credit_hours > 0)
);
GO

CREATE TABLE dbo.Prerequisite (
    course_id        INT NOT NULL,
    prereq_course_id INT NOT NULL,
    CONSTRAINT PK_Prerequisite          PRIMARY KEY (course_id, prereq_course_id),
    CONSTRAINT FK_Prerequisite_Course   FOREIGN KEY (course_id)        REFERENCES dbo.Course(course_id),
    CONSTRAINT FK_Prerequisite_Prereq   FOREIGN KEY (prereq_course_id) REFERENCES dbo.Course(course_id),
    CONSTRAINT CK_Prerequisite_not_self CHECK (course_id <> prereq_course_id)
);
GO

CREATE TABLE dbo.Field (
    field_id    INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(100)      NOT NULL,
    description VARCHAR(500)      NULL,
    CONSTRAINT PK_Field PRIMARY KEY (field_id)
);
GO

CREATE TABLE dbo.Research_Area (
    area_id     INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(150)      NOT NULL,
    description VARCHAR(500)      NULL,
    field_id    INT               NOT NULL,
    CONSTRAINT PK_Research_Area       PRIMARY KEY (area_id),
    CONSTRAINT FK_Research_Area_Field FOREIGN KEY (field_id) REFERENCES dbo.Field(field_id)
);
GO

CREATE TABLE dbo.Skill (
    skill_id    INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(100)      NOT NULL,
    category    VARCHAR(50)       NULL,
    description VARCHAR(500)      NULL,
    CONSTRAINT PK_Skill PRIMARY KEY (skill_id)
);
GO

CREATE TABLE dbo.Program_Field (
    program_id INT NOT NULL,
    field_id   INT NOT NULL,
    CONSTRAINT PK_Program_Field         PRIMARY KEY (program_id, field_id),
    CONSTRAINT FK_Program_Field_Program FOREIGN KEY (program_id) REFERENCES dbo.Program(program_id),
    CONSTRAINT FK_Program_Field_Field   FOREIGN KEY (field_id)   REFERENCES dbo.Field(field_id)
);
GO

CREATE TABLE dbo.University (
    uni_id      INT IDENTITY(1,1) NOT NULL,
    name        VARCHAR(150)      NOT NULL,
    country     VARCHAR(60)       NULL,
    city        VARCHAR(60)       NULL,
    description VARCHAR(500)      NULL,
    CONSTRAINT PK_University PRIMARY KEY (uni_id)
);
GO

CREATE TABLE dbo.GIU (
    uni_id INT NOT NULL,
    CONSTRAINT PK_GIU            PRIMARY KEY (uni_id),
    CONSTRAINT FK_GIU_University FOREIGN KEY (uni_id) REFERENCES dbo.University(uni_id)
);
GO

CREATE TABLE dbo.Partner_University (
    uni_id             INT          NOT NULL,
    partnership_status VARCHAR(30)  NULL,
    contact_info       VARCHAR(300) NULL,
    CONSTRAINT PK_Partner_University            PRIMARY KEY (uni_id),
    CONSTRAINT FK_Partner_University_University FOREIGN KEY (uni_id) REFERENCES dbo.University(uni_id)
);
GO

CREATE TABLE dbo.Partner_Department (
    pdept_id        INT IDENTITY(1,1) NOT NULL,
    name            VARCHAR(150)      NOT NULL,
    description     VARCHAR(500)      NULL,
    partner_uni_id  INT               NOT NULL,
    CONSTRAINT PK_Partner_Department      PRIMARY KEY (pdept_id),
    CONSTRAINT FK_Partner_Department_Uni  FOREIGN KEY (partner_uni_id) REFERENCES dbo.Partner_University(uni_id)
);
GO

CREATE TABLE dbo.Partner_Program (
    pprog_id     INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(150)      NOT NULL,
    degree_level VARCHAR(30)       NULL,
    description  VARCHAR(500)      NULL,
    pdept_id     INT               NOT NULL,
    CONSTRAINT PK_Partner_Program       PRIMARY KEY (pprog_id),
    CONSTRAINT FK_Partner_Program_Dept  FOREIGN KEY (pdept_id) REFERENCES dbo.Partner_Department(pdept_id)
);
GO

CREATE TABLE dbo.Partner_Program_Field (
    pprog_id INT NOT NULL,
    field_id INT NOT NULL,
    CONSTRAINT PK_Partner_Program_Field       PRIMARY KEY (pprog_id, field_id),
    CONSTRAINT FK_Partner_Program_Field_Prog  FOREIGN KEY (pprog_id) REFERENCES dbo.Partner_Program(pprog_id),
    CONSTRAINT FK_Partner_Program_Field_Field FOREIGN KEY (field_id) REFERENCES dbo.Field(field_id)
);
GO

CREATE TABLE dbo.Student (
    person_id        INT          NOT NULL,
    student_no       VARCHAR(20)  NOT NULL,
    current_semester INT          NULL,
    gpa              DECIMAL(3,2) NULL,
    language_level   VARCHAR(30)  NULL,
    cv               VARCHAR(300) NULL,
    program_id       INT          NOT NULL,
    CONSTRAINT PK_Student           PRIMARY KEY (person_id),
    CONSTRAINT UQ_Student_number    UNIQUE (student_no),
    CONSTRAINT FK_Student_Person    FOREIGN KEY (person_id)  REFERENCES dbo.Person(person_id),
    CONSTRAINT FK_Student_Program   FOREIGN KEY (program_id) REFERENCES dbo.Program(program_id),
    CONSTRAINT CK_Student_semester  CHECK (current_semester IS NULL OR current_semester BETWEEN 1 AND 20),
    CONSTRAINT CK_Student_gpa       CHECK (gpa IS NULL OR (gpa >= 0.00 AND gpa <= 5.00))
);
GO

CREATE TABLE dbo.Student_Interest (
    person_id INT          NOT NULL,
    interest  VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Student_Interest         PRIMARY KEY (person_id, interest),
    CONSTRAINT FK_Student_Interest_Student FOREIGN KEY (person_id) REFERENCES dbo.Student(person_id)
);
GO

CREATE TABLE dbo.Completed_Course (
    student_id INT NOT NULL,
    course_id  INT NOT NULL,
    CONSTRAINT PK_Completed_Course         PRIMARY KEY (student_id, course_id),
    CONSTRAINT FK_Completed_Course_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
    CONSTRAINT FK_Completed_Course_Course  FOREIGN KEY (course_id)  REFERENCES dbo.Course(course_id)
);
GO

CREATE TABLE dbo.Student_Skill (
    student_id INT NOT NULL,
    skill_id   INT NOT NULL,
    CONSTRAINT PK_Student_Skill         PRIMARY KEY (student_id, skill_id),
    CONSTRAINT FK_Student_Skill_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
    CONSTRAINT FK_Student_Skill_Skill   FOREIGN KEY (skill_id)   REFERENCES dbo.Skill(skill_id)
);
GO

CREATE TABLE dbo.GIU_Academic (
    person_id     INT         NOT NULL,
    academic_rank VARCHAR(50) NULL,
    dept_id       INT         NOT NULL,
    CONSTRAINT PK_GIU_Academic        PRIMARY KEY (person_id),
    CONSTRAINT FK_GIU_Academic_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id),
    CONSTRAINT FK_GIU_Academic_Dept   FOREIGN KEY (dept_id)   REFERENCES dbo.Department(dept_id)
);
GO

CREATE TABLE dbo.GIU_Interest (
    academic_id INT NOT NULL,
    area_id     INT NOT NULL,
    CONSTRAINT PK_GIU_Interest          PRIMARY KEY (academic_id, area_id),
    CONSTRAINT FK_GIU_Interest_Academic FOREIGN KEY (academic_id) REFERENCES dbo.GIU_Academic(person_id),
    CONSTRAINT FK_GIU_Interest_Area     FOREIGN KEY (area_id)     REFERENCES dbo.Research_Area(area_id)
);
GO

CREATE TABLE dbo.Partner_Professor (
    person_id INT         NOT NULL,
    title     VARCHAR(50) NULL,
    pdept_id  INT         NOT NULL,
    CONSTRAINT PK_Partner_Professor        PRIMARY KEY (person_id),
    CONSTRAINT FK_Partner_Professor_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id),
    CONSTRAINT FK_Partner_Professor_Dept   FOREIGN KEY (pdept_id)  REFERENCES dbo.Partner_Department(pdept_id)
);
GO

CREATE TABLE dbo.PP_Interest (
    partner_prof_id INT NOT NULL,
    area_id         INT NOT NULL,
    CONSTRAINT PK_PP_Interest      PRIMARY KEY (partner_prof_id, area_id),
    CONSTRAINT FK_PP_Interest_Prof FOREIGN KEY (partner_prof_id) REFERENCES dbo.Partner_Professor(person_id),
    CONSTRAINT FK_PP_Interest_Area FOREIGN KEY (area_id)         REFERENCES dbo.Research_Area(area_id)
);
GO

CREATE TABLE dbo.Company_Rep (
    person_id    INT          NOT NULL,
    company_name VARCHAR(150) NULL,
    sector       VARCHAR(100) NULL,
    position     VARCHAR(100) NULL,
    location     VARCHAR(100) NULL,
    CONSTRAINT PK_Company_Rep        PRIMARY KEY (person_id),
    CONSTRAINT FK_Company_Rep_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id)
);
GO

CREATE TABLE dbo.Topic_Provider (
    person_id INT NOT NULL,
    CONSTRAINT PK_Topic_Provider        PRIMARY KEY (person_id),
    CONSTRAINT FK_Topic_Provider_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id)
);
GO

CREATE TABLE dbo.Interviewer (
    interviewer_id INT IDENTITY(1,1) NOT NULL,
    role           VARCHAR(100)      NULL,
    person_id      INT               NOT NULL,
    CONSTRAINT PK_Interviewer        PRIMARY KEY (interviewer_id),
    CONSTRAINT FK_Interviewer_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id)
);
GO

CREATE TABLE dbo.Notification (
    notif_id     INT IDENTITY(1,1) NOT NULL,
    message      VARCHAR(500)      NOT NULL,
    [timestamp]  DATETIME          NOT NULL CONSTRAINT DF_Notification_ts   DEFAULT (GETDATE()),
    category     VARCHAR(30)       NULL,
    urgency      VARCHAR(20)       NULL,
    read_status  BIT               NOT NULL CONSTRAINT DF_Notification_read DEFAULT (0),
    recipient_id INT               NOT NULL,
    CONSTRAINT PK_Notification           PRIMARY KEY (notif_id),
    CONSTRAINT FK_Notification_Recipient FOREIGN KEY (recipient_id) REFERENCES dbo.Person(person_id)
);
GO

CREATE TABLE dbo.Funding_Opportunity (
    fund_id                INT IDENTITY(1,1) NOT NULL,
    name                   VARCHAR(150)      NOT NULL,
    agency                 VARCHAR(150)      NULL,
    type                   VARCHAR(50)       NULL,
    amount                 DECIMAL(12,2)     NULL,
    deadline               DATE              NULL,
    eligibility_conditions VARCHAR(500)      NULL,
    status                 VARCHAR(30)       NULL,
    CONSTRAINT PK_Funding_Opportunity PRIMARY KEY (fund_id),
    CONSTRAINT CK_Funding_amount      CHECK (amount IS NULL OR amount >= 0)
);
GO

CREATE TABLE dbo.Cooperation_Agreement (
    agreement_id   INT IDENTITY(1,1) NOT NULL,
    title          VARCHAR(200)      NOT NULL,
    scope          VARCHAR(500)      NULL,
    start_date     DATE              NOT NULL,
    end_date       DATE              NOT NULL,
    status         VARCHAR(30)       NOT NULL CONSTRAINT DF_Agreement_status DEFAULT ('Active'),
    partner_uni_id INT               NOT NULL,
    coordinator_id INT               NOT NULL,
    CONSTRAINT PK_Cooperation_Agreement      PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Agreement_Partner_Uni      FOREIGN KEY (partner_uni_id) REFERENCES dbo.Partner_University(uni_id),
    CONSTRAINT FK_Agreement_Coordinator      FOREIGN KEY (coordinator_id) REFERENCES dbo.GIU_Academic(person_id),
    CONSTRAINT CK_Agreement_status           CHECK (status IN ('Active','Expired','Terminated')),
    CONSTRAINT CK_Agreement_dates            CHECK (end_date >= start_date)
);
GO

CREATE TABLE dbo.Mobility_Agreement (
    agreement_id        INT          NOT NULL,
    exchange_terms      VARCHAR(500) NULL,
    double_degree_terms VARCHAR(500) NULL,
    seat_quota          INT          NULL,
    tuition_arrangement VARCHAR(300) NULL,
    CONSTRAINT PK_Mobility_Agreement      PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Mobility_Agreement_Coop FOREIGN KEY (agreement_id) REFERENCES dbo.Cooperation_Agreement(agreement_id),
    CONSTRAINT CK_Mobility_Agreement_quota CHECK (seat_quota IS NULL OR seat_quota >= 0)
);
GO

CREATE TABLE dbo.Mob_Agr_Semester (
    agreement_id INT         NOT NULL,
    semester     VARCHAR(30) NOT NULL,
    CONSTRAINT PK_Mob_Agr_Semester      PRIMARY KEY (agreement_id, semester),
    CONSTRAINT FK_Mob_Agr_Semester_Agr  FOREIGN KEY (agreement_id) REFERENCES dbo.Mobility_Agreement(agreement_id)
);
GO

CREATE TABLE dbo.Mob_Agr_Program (
    agreement_id INT NOT NULL,
    program_id   INT NOT NULL,
    CONSTRAINT PK_Mob_Agr_Program          PRIMARY KEY (agreement_id, program_id),
    CONSTRAINT FK_Mob_Agr_Program_Agr      FOREIGN KEY (agreement_id) REFERENCES dbo.Mobility_Agreement(agreement_id),
    CONSTRAINT FK_Mob_Agr_Program_Program  FOREIGN KEY (program_id)   REFERENCES dbo.Program(program_id)
);
GO

CREATE TABLE dbo.Research_Agreement (
    agreement_id      INT          NOT NULL,
    ip_terms          VARCHAR(500) NULL,
    funding_framework VARCHAR(300) NULL,
    CONSTRAINT PK_Research_Agreement      PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Research_Agreement_Coop FOREIGN KEY (agreement_id) REFERENCES dbo.Cooperation_Agreement(agreement_id)
);
GO

CREATE TABLE dbo.Res_Agr_Area (
    agreement_id INT NOT NULL,
    area_id      INT NOT NULL,
    CONSTRAINT PK_Res_Agr_Area      PRIMARY KEY (agreement_id, area_id),
    CONSTRAINT FK_Res_Agr_Area_Agr  FOREIGN KEY (agreement_id) REFERENCES dbo.Research_Agreement(agreement_id),
    CONSTRAINT FK_Res_Agr_Area_Area FOREIGN KEY (area_id)      REFERENCES dbo.Research_Area(area_id)
);
GO

CREATE TABLE dbo.General_MoU (
    agreement_id   INT          NOT NULL,
    intent         VARCHAR(500) NULL,
    collab_scope   VARCHAR(500) NULL,
    renewal_terms  VARCHAR(300) NULL,
    CONSTRAINT PK_General_MoU      PRIMARY KEY (agreement_id),
    CONSTRAINT FK_General_MoU_Coop FOREIGN KEY (agreement_id) REFERENCES dbo.Cooperation_Agreement(agreement_id)
);
GO

CREATE TABLE dbo.Opportunity (
    opp_id            INT IDENTITY(1,1) NOT NULL,
    title             VARCHAR(200)      NOT NULL,
    description       VARCHAR(1000)     NULL,
    type              VARCHAR(30)       NOT NULL,
    status            VARCHAR(30)       NOT NULL CONSTRAINT DF_Opportunity_status DEFAULT ('Open'),
    app_open_date     DATE              NULL,
    app_close_date    DATE              NULL,
    capacity          INT               NULL,
    location_mode     VARCHAR(30)       NULL,
    agreement_id      INT               NULL,
    offered_by_rep_id INT               NULL,
    CONSTRAINT PK_Opportunity           PRIMARY KEY (opp_id),
    CONSTRAINT FK_Opportunity_Agreement FOREIGN KEY (agreement_id)      REFERENCES dbo.Cooperation_Agreement(agreement_id),
    CONSTRAINT FK_Opportunity_Rep       FOREIGN KEY (offered_by_rep_id) REFERENCES dbo.Company_Rep(person_id),
    CONSTRAINT CK_Opportunity_type      CHECK (type IN ('Thesis Topic','Short Program','Mobility Program')),
    CONSTRAINT CK_Opportunity_status    CHECK (status IN ('Open','Closed','Cancelled')),
    CONSTRAINT CK_Opportunity_capacity  CHECK (capacity IS NULL OR capacity > 0),
    CONSTRAINT CK_Opportunity_dates     CHECK (app_close_date IS NULL OR app_open_date IS NULL
                                               OR app_close_date >= app_open_date)
);
GO

CREATE TABLE dbo.Opp_Language_Req (
    opp_id       INT         NOT NULL,
    language_req VARCHAR(50) NOT NULL,
    CONSTRAINT PK_Opp_Language_Req     PRIMARY KEY (opp_id, language_req),
    CONSTRAINT FK_Opp_Language_Req_Opp FOREIGN KEY (opp_id) REFERENCES dbo.Opportunity(opp_id)
);
GO

CREATE TABLE dbo.Opp_Relevant_Date (
    opp_id        INT  NOT NULL,
    relevant_date DATE NOT NULL,
    CONSTRAINT PK_Opp_Relevant_Date     PRIMARY KEY (opp_id, relevant_date),
    CONSTRAINT FK_Opp_Relevant_Date_Opp FOREIGN KEY (opp_id) REFERENCES dbo.Opportunity(opp_id)
);
GO

CREATE TABLE dbo.Opp_Field (
    opp_id   INT NOT NULL,
    field_id INT NOT NULL,
    CONSTRAINT PK_Opp_Field       PRIMARY KEY (opp_id, field_id),
    CONSTRAINT FK_Opp_Field_Opp   FOREIGN KEY (opp_id)   REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Opp_Field_Field FOREIGN KEY (field_id) REFERENCES dbo.Field(field_id)
);
GO

CREATE TABLE dbo.Opp_Eligible_Program (
    opp_id     INT NOT NULL,
    program_id INT NOT NULL,
    CONSTRAINT PK_Opp_Eligible_Program         PRIMARY KEY (opp_id, program_id),
    CONSTRAINT FK_Opp_Eligible_Program_Opp     FOREIGN KEY (opp_id)     REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Opp_Eligible_Program_Program FOREIGN KEY (program_id) REFERENCES dbo.Program(program_id)
);
GO

CREATE TABLE dbo.Opp_Prereq_Course (
    opp_id    INT NOT NULL,
    course_id INT NOT NULL,
    CONSTRAINT PK_Opp_Prereq_Course        PRIMARY KEY (opp_id, course_id),
    CONSTRAINT FK_Opp_Prereq_Course_Opp    FOREIGN KEY (opp_id)    REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Opp_Prereq_Course_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id)
);
GO

CREATE TABLE dbo.Opp_Skill (
    opp_id   INT NOT NULL,
    skill_id INT NOT NULL,
    CONSTRAINT PK_Opp_Skill       PRIMARY KEY (opp_id, skill_id),
    CONSTRAINT FK_Opp_Skill_Opp   FOREIGN KEY (opp_id)   REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Opp_Skill_Skill FOREIGN KEY (skill_id) REFERENCES dbo.Skill(skill_id)
);
GO

CREATE TABLE dbo.Thesis_Topic (
    opp_id              INT          NOT NULL,
    expected_outcomes   VARCHAR(500) NULL,
    funding_info        VARCHAR(300) NULL,
    travel_info         VARCHAR(300) NULL,
    accommodation_info  VARCHAR(300) NULL,
    provider_id         INT          NOT NULL,
    supervisor_id       INT          NOT NULL,
    co_supervisor_id    INT          NULL,
    CONSTRAINT PK_Thesis_Topic               PRIMARY KEY (opp_id),
    CONSTRAINT FK_Thesis_Topic_Opp           FOREIGN KEY (opp_id)           REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Thesis_Topic_Provider      FOREIGN KEY (provider_id)      REFERENCES dbo.Topic_Provider(person_id),
    CONSTRAINT FK_Thesis_Topic_Supervisor    FOREIGN KEY (supervisor_id)    REFERENCES dbo.GIU_Academic(person_id),
    CONSTRAINT FK_Thesis_Topic_CoSupervisor  FOREIGN KEY (co_supervisor_id) REFERENCES dbo.Partner_Professor(person_id)
);
GO

CREATE TABLE dbo.Thesis_Area (
    opp_id  INT NOT NULL,
    area_id INT NOT NULL,
    CONSTRAINT PK_Thesis_Area       PRIMARY KEY (opp_id, area_id),
    CONSTRAINT FK_Thesis_Area_Topic FOREIGN KEY (opp_id)  REFERENCES dbo.Thesis_Topic(opp_id),
    CONSTRAINT FK_Thesis_Area_Area  FOREIGN KEY (area_id) REFERENCES dbo.Research_Area(area_id)
);
GO

CREATE TABLE dbo.Short_Program (
    opp_id               INT          NOT NULL,
    duration             VARCHAR(50)  NULL,
    location             VARCHAR(100) NULL,
    hosting_arrangements VARCHAR(300) NULL,
    host_uni_id          INT          NULL,
    CONSTRAINT PK_Short_Program         PRIMARY KEY (opp_id),
    CONSTRAINT FK_Short_Program_Opp     FOREIGN KEY (opp_id)      REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Short_Program_HostUni FOREIGN KEY (host_uni_id) REFERENCES dbo.University(uni_id)
);
GO

CREATE TABLE dbo.Mobility_Program (
    opp_id         INT         NOT NULL,
    mobility_type  VARCHAR(50) NULL,
    duration       VARCHAR(50) NULL,
    sending_uni_id INT         NULL,
    host_uni_id    INT         NULL,
    CONSTRAINT PK_Mobility_Program          PRIMARY KEY (opp_id),
    CONSTRAINT FK_Mobility_Program_Opp      FOREIGN KEY (opp_id)         REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT FK_Mobility_Program_SendUni  FOREIGN KEY (sending_uni_id) REFERENCES dbo.University(uni_id),
    CONSTRAINT FK_Mobility_Program_HostUni  FOREIGN KEY (host_uni_id)    REFERENCES dbo.University(uni_id)
);
GO

CREATE TABLE dbo.Application (
    app_id        INT IDENTITY(1,1) NOT NULL,
    app_date      DATE              NOT NULL CONSTRAINT DF_Application_date   DEFAULT (CAST(GETDATE() AS DATE)),
    status        VARCHAR(20)       NOT NULL CONSTRAINT DF_Application_status DEFAULT ('Pending'),
    decision_date DATE              NULL,
    info          VARCHAR(500)      NULL,
    student_id    INT               NOT NULL,
    opp_id        INT               NOT NULL,
    CONSTRAINT PK_Application          PRIMARY KEY (app_id),
    CONSTRAINT UQ_Application_once     UNIQUE (student_id, opp_id),
    CONSTRAINT FK_Application_Student  FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
    CONSTRAINT FK_Application_Opp      FOREIGN KEY (opp_id)     REFERENCES dbo.Opportunity(opp_id),
    CONSTRAINT CK_Application_status   CHECK (status IN ('Pending','Accepted','Rejected','Withdrawn'))
);
GO

CREATE TABLE dbo.Application_Document (
    app_id      INT          NOT NULL,
    doc_type    VARCHAR(50)  NOT NULL,
    file_ref    VARCHAR(300) NULL,
    upload_date DATE         NOT NULL CONSTRAINT DF_App_Document_date DEFAULT (CAST(GETDATE() AS DATE)),
    CONSTRAINT PK_Application_Document     PRIMARY KEY (app_id, doc_type),
    CONSTRAINT FK_Application_Document_App FOREIGN KEY (app_id) REFERENCES dbo.Application(app_id)
);
GO

CREATE TABLE dbo.Interview (
    interview_id  INT IDENTITY(1,1) NOT NULL,
    [date]        DATE              NULL,
    [time]        TIME              NULL,
    location_mode VARCHAR(30)       NULL,
    outcome       VARCHAR(50)       NULL,
    notes         VARCHAR(500)      NULL,
    app_id        INT               NOT NULL,
    CONSTRAINT PK_Interview     PRIMARY KEY (interview_id),
    CONSTRAINT FK_Interview_App FOREIGN KEY (app_id) REFERENCES dbo.Application(app_id)
);
GO

CREATE TABLE dbo.Conducts_Interview (
    interviewer_id INT NOT NULL,
    interview_id   INT NOT NULL,
    CONSTRAINT PK_Conducts_Interview             PRIMARY KEY (interviewer_id, interview_id),
    CONSTRAINT FK_Conducts_Interview_Interviewer FOREIGN KEY (interviewer_id) REFERENCES dbo.Interviewer(interviewer_id),
    CONSTRAINT FK_Conducts_Interview_Interview   FOREIGN KEY (interview_id)   REFERENCES dbo.Interview(interview_id)
);
GO

CREATE TABLE dbo.Participation (
    part_id    INT IDENTITY(1,1) NOT NULL,
    status     VARCHAR(30)       NOT NULL CONSTRAINT DF_Participation_status DEFAULT ('Ongoing'),
    start_date DATE              NULL,
    end_date   DATE              NULL,
    app_id     INT               NOT NULL,
    CONSTRAINT PK_Participation      PRIMARY KEY (part_id),
    CONSTRAINT UQ_Participation_app  UNIQUE (app_id),
    CONSTRAINT FK_Participation_App  FOREIGN KEY (app_id) REFERENCES dbo.Application(app_id),
    CONSTRAINT CK_Participation_status CHECK (status IN ('Ongoing','Completed','Cancelled')),
    CONSTRAINT CK_Participation_dates  CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);
GO

CREATE TABLE dbo.Mobility (
    part_id           INT          NOT NULL,
    pre_travel_status VARCHAR(50)  NULL,
    during_status     VARCHAR(50)  NULL,
    post_status       VARCHAR(50)  NULL,
    final_outcome     VARCHAR(300) NULL,
    host_uni_id       INT          NULL,
    CONSTRAINT PK_Mobility         PRIMARY KEY (part_id),
    CONSTRAINT FK_Mobility_Part    FOREIGN KEY (part_id)     REFERENCES dbo.Participation(part_id),
    CONSTRAINT FK_Mobility_HostUni FOREIGN KEY (host_uni_id) REFERENCES dbo.University(uni_id)
);
GO

CREATE TABLE dbo.Program_Participation (
    part_id        INT         NOT NULL,
    payment_status VARCHAR(30) NULL,
    visa_status    VARCHAR(30) NULL,
    travel_status  VARCHAR(30) NULL,
    CONSTRAINT PK_Program_Participation      PRIMARY KEY (part_id),
    CONSTRAINT FK_Program_Participation_Part FOREIGN KEY (part_id) REFERENCES dbo.Participation(part_id)
);
GO

CREATE TABLE dbo.Course_Equivalency (
    part_id             INT          NOT NULL,
    host_course_title   VARCHAR(150) NOT NULL,
    host_credits        DECIMAL(4,1) NULL,
    transferred_credits DECIMAL(4,1) NULL,
    approval_status     VARCHAR(30)  NOT NULL CONSTRAINT DF_Course_Equiv_status DEFAULT ('Pending'),
    giu_course_id       INT          NULL,
    CONSTRAINT PK_Course_Equivalency        PRIMARY KEY (part_id, host_course_title),
    CONSTRAINT FK_Course_Equivalency_Mob    FOREIGN KEY (part_id)       REFERENCES dbo.Mobility(part_id),
    CONSTRAINT FK_Course_Equivalency_Course FOREIGN KEY (giu_course_id) REFERENCES dbo.Course(course_id),
    CONSTRAINT CK_Course_Equivalency_status CHECK (approval_status IN ('Pending','Approved','Rejected')),
    CONSTRAINT CK_Course_Equivalency_credits CHECK ((host_credits IS NULL OR host_credits >= 0)
                                                    AND (transferred_credits IS NULL OR transferred_credits >= 0))
);
GO

CREATE TABLE dbo.Fund_Supports_Mobility (
    fund_id INT NOT NULL,
    part_id INT NOT NULL,
    CONSTRAINT PK_Fund_Supports_Mobility      PRIMARY KEY (fund_id, part_id),
    CONSTRAINT FK_Fund_Supports_Mobility_Fund FOREIGN KEY (fund_id) REFERENCES dbo.Funding_Opportunity(fund_id),
    CONSTRAINT FK_Fund_Supports_Mobility_Mob  FOREIGN KEY (part_id) REFERENCES dbo.Mobility(part_id)
);
GO

CREATE TABLE dbo.Professor_Visit (
    visit_id          INT IDENTITY(1,1) NOT NULL,
    start_date        DATE              NOT NULL,
    end_date          DATE              NOT NULL,
    purpose           VARCHAR(300)      NULL,
    travel_arr        VARCHAR(300)      NULL,
    accommodation_arr VARCHAR(300)      NULL,
    status            VARCHAR(30)       NOT NULL CONSTRAINT DF_Visit_status DEFAULT ('Planned'),
    follow_up_report  VARCHAR(1000)     NULL,
    partner_prof_id   INT               NOT NULL,
    host_faculty_id   INT               NOT NULL,
    coordinator_id    INT               NOT NULL,
    agreement_id      INT               NULL,
    CONSTRAINT PK_Professor_Visit        PRIMARY KEY (visit_id),
    CONSTRAINT FK_Visit_Partner_Prof     FOREIGN KEY (partner_prof_id) REFERENCES dbo.Partner_Professor(person_id),
    CONSTRAINT FK_Visit_Host_Faculty     FOREIGN KEY (host_faculty_id) REFERENCES dbo.Faculty(faculty_id),
    CONSTRAINT FK_Visit_Coordinator      FOREIGN KEY (coordinator_id)  REFERENCES dbo.GIU_Academic(person_id),
    CONSTRAINT FK_Visit_Agreement        FOREIGN KEY (agreement_id)    REFERENCES dbo.Cooperation_Agreement(agreement_id),
    CONSTRAINT CK_Visit_status           CHECK (status IN ('Requested','Planned','Ongoing','Completed','Cancelled')),
    CONSTRAINT CK_Visit_dates            CHECK (end_date >= start_date)
);
GO

CREATE TABLE dbo.Visit_Outcome (
    visit_id INT          NOT NULL,
    outcome  VARCHAR(200) NOT NULL,
    CONSTRAINT PK_Visit_Outcome       PRIMARY KEY (visit_id, outcome),
    CONSTRAINT FK_Visit_Outcome_Visit FOREIGN KEY (visit_id) REFERENCES dbo.Professor_Visit(visit_id)
);
GO

CREATE TABLE dbo.Agenda_Item (
    visit_id      INT          NOT NULL,
    seq_no        INT          NOT NULL,
    activity_type VARCHAR(30)  NULL,
    title         VARCHAR(200) NOT NULL,
    date_time     DATETIME     NULL,
    location      VARCHAR(100) NULL,
    audience      VARCHAR(100) NULL,
    CONSTRAINT PK_Agenda_Item       PRIMARY KEY (visit_id, seq_no),
    CONSTRAINT FK_Agenda_Item_Visit FOREIGN KEY (visit_id) REFERENCES dbo.Professor_Visit(visit_id),
    CONSTRAINT CK_Agenda_Item_seq   CHECK (seq_no > 0)
);
GO

CREATE TABLE dbo.Research_Project (
    project_id       INT IDENTITY(1,1) NOT NULL,
    title            VARCHAR(200)      NOT NULL,
    description      VARCHAR(1000)     NULL,
    status           VARCHAR(30)       NOT NULL CONSTRAINT DF_Project_status DEFAULT ('Ongoing'),
    start_date       DATE              NULL,
    end_date         DATE              NULL,
    res_agreement_id INT               NULL,
    CONSTRAINT PK_Research_Project     PRIMARY KEY (project_id),
    CONSTRAINT FK_Research_Project_Agr FOREIGN KEY (res_agreement_id) REFERENCES dbo.Research_Agreement(agreement_id),
    CONSTRAINT CK_Research_Project_status CHECK (status IN ('Ongoing','Completed','Cancelled')),
    CONSTRAINT CK_Research_Project_dates  CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);
GO

CREATE TABLE dbo.Project_Deadline (
    project_id INT  NOT NULL,
    deadline   DATE NOT NULL,
    CONSTRAINT PK_Project_Deadline         PRIMARY KEY (project_id, deadline),
    CONSTRAINT FK_Project_Deadline_Project FOREIGN KEY (project_id) REFERENCES dbo.Research_Project(project_id)
);
GO

CREATE TABLE dbo.Project_Area (
    project_id INT NOT NULL,
    area_id    INT NOT NULL,
    CONSTRAINT PK_Project_Area         PRIMARY KEY (project_id, area_id),
    CONSTRAINT FK_Project_Area_Project FOREIGN KEY (project_id) REFERENCES dbo.Research_Project(project_id),
    CONSTRAINT FK_Project_Area_Area    FOREIGN KEY (area_id)    REFERENCES dbo.Research_Area(area_id)
);
GO

CREATE TABLE dbo.GIU_Participates (
    academic_id INT         NOT NULL,
    project_id  INT         NOT NULL,
    role        VARCHAR(50) NULL,
    CONSTRAINT PK_GIU_Participates          PRIMARY KEY (academic_id, project_id),
    CONSTRAINT FK_GIU_Participates_Academic FOREIGN KEY (academic_id) REFERENCES dbo.GIU_Academic(person_id),
    CONSTRAINT FK_GIU_Participates_Project  FOREIGN KEY (project_id)  REFERENCES dbo.Research_Project(project_id)
);
GO

CREATE TABLE dbo.PP_Participates (
    partner_prof_id INT         NOT NULL,
    project_id      INT         NOT NULL,
    role            VARCHAR(50) NULL,
    CONSTRAINT PK_PP_Participates         PRIMARY KEY (partner_prof_id, project_id),
    CONSTRAINT FK_PP_Participates_Prof    FOREIGN KEY (partner_prof_id) REFERENCES dbo.Partner_Professor(person_id),
    CONSTRAINT FK_PP_Participates_Project FOREIGN KEY (project_id)      REFERENCES dbo.Research_Project(project_id)
);
GO

CREATE TABLE dbo.Research_Output (
    output_id  INT IDENTITY(1,1) NOT NULL,
    type       VARCHAR(30)       NULL,
    title      VARCHAR(200)      NOT NULL,
    [date]     DATE              NULL,
    reference  VARCHAR(200)      NULL,
    status     VARCHAR(30)       NULL,
    project_id INT               NOT NULL,
    CONSTRAINT PK_Research_Output         PRIMARY KEY (output_id),
    CONSTRAINT FK_Research_Output_Project FOREIGN KEY (project_id) REFERENCES dbo.Research_Project(project_id),
    CONSTRAINT CK_Research_Output_type    CHECK (type IS NULL OR type IN ('Publication','Deliverable','Dataset','Report'))
);
GO

CREATE TABLE dbo.Project_Targets_Fund (
    project_id INT NOT NULL,
    fund_id    INT NOT NULL,
    CONSTRAINT PK_Project_Targets_Fund         PRIMARY KEY (project_id, fund_id),
    CONSTRAINT FK_Project_Targets_Fund_Project FOREIGN KEY (project_id) REFERENCES dbo.Research_Project(project_id),
    CONSTRAINT FK_Project_Targets_Fund_Fund    FOREIGN KEY (fund_id)    REFERENCES dbo.Funding_Opportunity(fund_id)
);
GO

GO
