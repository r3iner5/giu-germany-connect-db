CREATE OR ALTER FUNCTION dbo.ViewPersonInfo (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT  p.person_id,
            p.full_name,
            p.email,
            p.phone,
            p.account_status,
            ISNULL(STUFF(
                  CASE WHEN s.person_id  IS NOT NULL THEN ', Student'                ELSE '' END
                + CASE WHEN ga.person_id IS NOT NULL THEN ', GIU Academic'           ELSE '' END
                + CASE WHEN pp.person_id IS NOT NULL THEN ', Partner Professor'      ELSE '' END
                + CASE WHEN cr.person_id IS NOT NULL THEN ', Company Representative' ELSE '' END
                , 1, 2, ''), 'None')                  AS roles,
            s.student_no,
            s.current_semester,
            s.gpa,
            s.language_level,
            s.cv,
            pr.name                                   AS program_name,
            ga.academic_rank,
            d.name                                    AS giu_department,
            pp.title                                  AS professor_title,
            pd.name                                   AS partner_department,
            pu.name                                   AS partner_university,
            cr.company_name,
            cr.sector                                 AS company_sector,
            cr.position                               AS company_position,
            cr.location                               AS company_location
    FROM dbo.Person p
    LEFT JOIN dbo.Student           s  ON s.person_id  = p.person_id
    LEFT JOIN dbo.Program           pr ON pr.program_id = s.program_id
    LEFT JOIN dbo.GIU_Academic      ga ON ga.person_id = p.person_id
    LEFT JOIN dbo.Department        d  ON d.dept_id    = ga.dept_id
    LEFT JOIN dbo.Partner_Professor pp ON pp.person_id = p.person_id
    LEFT JOIN dbo.Partner_Department pd ON pd.pdept_id = pp.pdept_id
    LEFT JOIN dbo.University        pu ON pu.uni_id    = pd.partner_uni_id
    LEFT JOIN dbo.Company_Rep       cr ON cr.person_id = p.person_id
    WHERE p.person_id = @person_id
);
GO

CREATE OR ALTER PROCEDURE dbo.AddStudent
    @full_name        VARCHAR(150),
    @email            VARCHAR(150),
    @phone            VARCHAR(30)  = NULL,
    @student_no       VARCHAR(20),
    @current_semester INT          = NULL,
    @gpa              DECIMAL(3,2) = NULL,
    @language_level   VARCHAR(30)  = NULL,
    @cv               VARCHAR(300) = NULL,
    @program_id       INT,
    @person_id        INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@full_name)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'Full name and email are required.', 1;
    IF NULLIF(LTRIM(RTRIM(@student_no)), '') IS NULL
        THROW 50001, 'Student number is required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Person WHERE email = @email)
        THROW 50002, 'A person with this email already exists.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Student WHERE student_no = @student_no)
        THROW 50002, 'A student with this student number already exists.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Program WHERE program_id = @program_id)
        THROW 50003, 'The program does not exist.', 1;
    IF @gpa IS NOT NULL AND (@gpa < 0 OR @gpa > 5)
        THROW 50004, 'GPA must be between 0.00 and 5.00.', 1;
    IF @current_semester IS NOT NULL AND (@current_semester < 1 OR @current_semester > 20)
        THROW 50004, 'Current semester must be between 1 and 20.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Person (full_name, email, phone)
        VALUES (@full_name, @email, @phone);
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.Student (person_id, student_no, current_semester, gpa, language_level, cv, program_id)
        VALUES (@person_id, @student_no, @current_semester, @gpa, @language_level, @cv, @program_id);

        COMMIT TRANSACTION;

        PRINT 'Student added with person_id ' + CAST(@person_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @person_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddGIUAcademic
    @full_name     VARCHAR(150),
    @email         VARCHAR(150),
    @phone         VARCHAR(30) = NULL,
    @academic_rank VARCHAR(50) = NULL,
    @dept_id       INT,
    @person_id     INT         = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@full_name)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'Full name and email are required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Person WHERE email = @email)
        THROW 50002, 'A person with this email already exists.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE dept_id = @dept_id)
        THROW 50003, 'The department does not exist.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Person (full_name, email, phone)
        VALUES (@full_name, @email, @phone);
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.GIU_Academic (person_id, academic_rank, dept_id)
        VALUES (@person_id, @academic_rank, @dept_id);

        COMMIT TRANSACTION;

        PRINT 'GIU academic added with person_id ' + CAST(@person_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @person_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerProfessor
    @full_name VARCHAR(150),
    @email     VARCHAR(150),
    @phone     VARCHAR(30) = NULL,
    @title     VARCHAR(50) = NULL,
    @pdept_id  INT,
    @person_id INT         = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@full_name)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'Full name and email are required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Person WHERE email = @email)
        THROW 50002, 'A person with this email already exists.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Department WHERE pdept_id = @pdept_id)
        THROW 50003, 'The partner department does not exist.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Person (full_name, email, phone)
        VALUES (@full_name, @email, @phone);
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.Partner_Professor (person_id, title, pdept_id)
        VALUES (@person_id, @title, @pdept_id);

        COMMIT TRANSACTION;

        PRINT 'Partner professor added with person_id ' + CAST(@person_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @person_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCompanyRep
    @full_name    VARCHAR(150),
    @email        VARCHAR(150),
    @phone        VARCHAR(30)  = NULL,
    @company_name VARCHAR(150) = NULL,
    @sector       VARCHAR(100) = NULL,
    @position     VARCHAR(100) = NULL,
    @location     VARCHAR(100) = NULL,
    @person_id    INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@full_name)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50001, 'Full name and email are required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Person WHERE email = @email)
        THROW 50002, 'A person with this email already exists.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Person (full_name, email, phone)
        VALUES (@full_name, @email, @phone);
        SET @person_id = SCOPE_IDENTITY();

        INSERT INTO dbo.Company_Rep (person_id, company_name, sector, position, location)
        VALUES (@person_id, @company_name, @sector, @position, @location);

        COMMIT TRANSACTION;

        PRINT 'Company representative added with person_id ' + CAST(@person_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @person_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdatePersonContact
    @person_id INT,
    @email     VARCHAR(150) = NULL,
    @phone     VARCHAR(30)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @person_id)
        THROW 50003, 'The person does not exist.', 1;
    IF @email IS NOT NULL AND NULLIF(LTRIM(RTRIM(@email)), '') IS NULL
        THROW 50004, 'Email cannot be blank.', 1;
    IF @email IS NOT NULL
       AND EXISTS (SELECT 1 FROM dbo.Person WHERE email = @email AND person_id <> @person_id)
        THROW 50002, 'This email already belongs to another person.', 1;

    UPDATE dbo.Person
    SET email = ISNULL(@email, email),
        phone = ISNULL(@phone, phone)
    WHERE person_id = @person_id;

    PRINT 'Contact details updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateAccountStatus
    @person_id      INT,
    @account_status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @person_id)
        THROW 50003, 'The person does not exist.', 1;
    IF @account_status IS NULL OR @account_status NOT IN ('Active', 'Inactive', 'Suspended')
        THROW 50004, 'Account status must be Active, Inactive or Suspended.', 1;

    UPDATE dbo.Person
    SET account_status = @account_status
    WHERE person_id = @person_id;

    PRINT 'Account status updated.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RegisterTopicProvider
    @person_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @person_id)
        THROW 50003, 'The person does not exist.', 1;
    IF NOT (   EXISTS (SELECT 1 FROM dbo.GIU_Academic      WHERE person_id = @person_id)
            OR EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @person_id)
            OR EXISTS (SELECT 1 FROM dbo.Company_Rep       WHERE person_id = @person_id))
        THROW 50005, 'Only a GIU academic, partner professor or company representative can be a topic provider.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Topic_Provider WHERE person_id = @person_id)
        THROW 50002, 'This person is already a registered topic provider.', 1;

    INSERT INTO dbo.Topic_Provider (person_id) VALUES (@person_id);

    PRINT 'Topic provider registered.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.RegisterInterviewer
    @person_id      INT,
    @role           VARCHAR(100) = NULL,
    @interviewer_id INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @person_id)
        THROW 50003, 'The person does not exist.', 1;
    IF NOT (   EXISTS (SELECT 1 FROM dbo.GIU_Academic      WHERE person_id = @person_id)
            OR EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @person_id)
            OR EXISTS (SELECT 1 FROM dbo.Company_Rep       WHERE person_id = @person_id))
        THROW 50005, 'Only a GIU academic, partner professor or company representative can be an interviewer.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Interviewer WHERE person_id = @person_id)
        THROW 50002, 'This person is already registered as an interviewer.', 1;

    IF NULLIF(LTRIM(RTRIM(@role)), '') IS NULL
    BEGIN
        SELECT @role = COALESCE(
                  (SELECT academic_rank        FROM dbo.GIU_Academic      WHERE person_id = @person_id),
                  (SELECT 'Partner Professor'  FROM dbo.Partner_Professor WHERE person_id = @person_id),
                  (SELECT 'Company Representative' FROM dbo.Company_Rep   WHERE person_id = @person_id));
    END;

    INSERT INTO dbo.Interviewer (role, person_id)
    VALUES (@role, @person_id);
    SET @interviewer_id = SCOPE_IDENTITY();

    PRINT 'Interviewer registered with interviewer_id ' + CAST(@interviewer_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddFaculty
    @name        VARCHAR(150),
    @description VARCHAR(500) = NULL,
    @faculty_id  INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Faculty name is required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Faculty WHERE name = @name)
        THROW 50002, 'A faculty with this name already exists.', 1;

    INSERT INTO dbo.Faculty (name, description)
    VALUES (@name, @description);
    SET @faculty_id = SCOPE_IDENTITY();

    PRINT 'Faculty added with faculty_id ' + CAST(@faculty_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddDepartment
    @name        VARCHAR(150),
    @description VARCHAR(500) = NULL,
    @faculty_id  INT,
    @dept_id     INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Department name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Faculty WHERE faculty_id = @faculty_id)
        THROW 50003, 'The faculty does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Department WHERE name = @name AND faculty_id = @faculty_id)
        THROW 50002, 'This faculty already has a department with this name.', 1;

    INSERT INTO dbo.Department (name, description, faculty_id)
    VALUES (@name, @description, @faculty_id);
    SET @dept_id = SCOPE_IDENTITY();

    PRINT 'Department added with dept_id ' + CAST(@dept_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddProgram
    @name               VARCHAR(150),
    @degree_level       VARCHAR(30)  = NULL,
    @total_credit_hours INT          = NULL,
    @description        VARCHAR(500) = NULL,
    @dept_id            INT,
    @program_id         INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Program name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Department WHERE dept_id = @dept_id)
        THROW 50003, 'The department does not exist.', 1;
    IF @total_credit_hours IS NOT NULL AND @total_credit_hours <= 0
        THROW 50004, 'Total credit hours must be positive.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Program WHERE name = @name AND dept_id = @dept_id)
        THROW 50002, 'This department already has a program with this name.', 1;

    INSERT INTO dbo.Program (name, degree_level, total_credit_hours, description, dept_id)
    VALUES (@name, @degree_level, @total_credit_hours, @description, @dept_id);
    SET @program_id = SCOPE_IDENTITY();

    PRINT 'Program added with program_id ' + CAST(@program_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.ClassifyProgram
    @program_id INT,
    @field_id   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Program WHERE program_id = @program_id)
        THROW 50003, 'The program does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Field WHERE field_id = @field_id)
        THROW 50003, 'The field does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Program_Field WHERE program_id = @program_id AND field_id = @field_id)
        THROW 50002, 'The program is already classified under this field.', 1;

    INSERT INTO dbo.Program_Field (program_id, field_id)
    VALUES (@program_id, @field_id);

    PRINT 'Program classified under the field.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCourse
    @code         VARCHAR(20),
    @title        VARCHAR(150),
    @credit_hours INT = NULL,
    @level        INT = NULL,
    @program_id   INT,
    @course_id    INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@code)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@title)), '') IS NULL
        THROW 50001, 'Course code and title are required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Course WHERE code = @code)
        THROW 50002, 'A course with this code already exists.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Program WHERE program_id = @program_id)
        THROW 50003, 'The owning program does not exist.', 1;
    IF @credit_hours IS NOT NULL AND @credit_hours <= 0
        THROW 50004, 'Credit hours must be positive.', 1;

    INSERT INTO dbo.Course (code, title, credit_hours, [level], program_id)
    VALUES (@code, @title, @credit_hours, @level, @program_id);
    SET @course_id = SCOPE_IDENTITY();

    PRINT 'Course added with course_id ' + CAST(@course_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPrerequisite
    @course_id        INT,
    @prereq_course_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @loop BIT = 0;

    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id = @course_id)
        THROW 50003, 'The course does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id = @prereq_course_id)
        THROW 50003, 'The prerequisite course does not exist.', 1;
    IF @course_id = @prereq_course_id
        THROW 50004, 'A course cannot be its own prerequisite.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Prerequisite
               WHERE course_id = @course_id AND prereq_course_id = @prereq_course_id)
        THROW 50002, 'This prerequisite already exists.', 1;

    ;WITH chain AS (
        SELECT prereq_course_id
        FROM dbo.Prerequisite
        WHERE course_id = @prereq_course_id
        UNION ALL
        SELECT p.prereq_course_id
        FROM dbo.Prerequisite p
        JOIN chain c ON p.course_id = c.prereq_course_id
    )
    SELECT @loop = CASE WHEN EXISTS (SELECT 1 FROM chain WHERE prereq_course_id = @course_id)
                        THEN 1 ELSE 0 END
    OPTION (MAXRECURSION 200);

    IF @loop = 1
        THROW 50005, 'This prerequisite would create a circular dependency between courses.', 1;

    INSERT INTO dbo.Prerequisite (course_id, prereq_course_id)
    VALUES (@course_id, @prereq_course_id);

    PRINT 'Prerequisite added.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddField
    @name        VARCHAR(100),
    @description VARCHAR(500) = NULL,
    @field_id    INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Field name is required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Field WHERE name = @name)
        THROW 50002, 'A field with this name already exists.', 1;

    INSERT INTO dbo.Field (name, description)
    VALUES (@name, @description);
    SET @field_id = SCOPE_IDENTITY();

    PRINT 'Field added with field_id ' + CAST(@field_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddResearchArea
    @name        VARCHAR(150),
    @description VARCHAR(500) = NULL,
    @field_id    INT,
    @area_id     INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Research area name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Field WHERE field_id = @field_id)
        THROW 50003, 'The field does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Research_Area WHERE name = @name)
        THROW 50002, 'A research area with this name already exists.', 1;

    INSERT INTO dbo.Research_Area (name, description, field_id)
    VALUES (@name, @description, @field_id);
    SET @area_id = SCOPE_IDENTITY();

    PRINT 'Research area added with area_id ' + CAST(@area_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddSkill
    @name        VARCHAR(100),
    @category    VARCHAR(50)  = NULL,
    @description VARCHAR(500) = NULL,
    @skill_id    INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Skill name is required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Skill WHERE name = @name)
        THROW 50002, 'A skill with this name already exists.', 1;

    INSERT INTO dbo.Skill (name, category, description)
    VALUES (@name, @category, @description);
    SET @skill_id = SCOPE_IDENTITY();

    PRINT 'Skill added with skill_id ' + CAST(@skill_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerUniversity
    @name               VARCHAR(150),
    @country            VARCHAR(60)  = NULL,
    @city               VARCHAR(60)  = NULL,
    @description        VARCHAR(500) = NULL,
    @partnership_status VARCHAR(30)  = NULL,
    @contact_info       VARCHAR(300) = NULL,
    @uni_id             INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'University name is required.', 1;
    IF EXISTS (SELECT 1 FROM dbo.University WHERE name = @name)
        THROW 50002, 'A university with this name already exists.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.University (name, country, city, description)
        VALUES (@name, @country, @city, @description);
        SET @uni_id = SCOPE_IDENTITY();

        INSERT INTO dbo.Partner_University (uni_id, partnership_status, contact_info)
        VALUES (@uni_id, @partnership_status, @contact_info);

        COMMIT TRANSACTION;

        PRINT 'Partner university added with uni_id ' + CAST(@uni_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @uni_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerDepartment
    @name           VARCHAR(150),
    @description    VARCHAR(500) = NULL,
    @partner_uni_id INT,
    @pdept_id       INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Partner department name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_University WHERE uni_id = @partner_uni_id)
        THROW 50003, 'The partner university does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Partner_Department
               WHERE name = @name AND partner_uni_id = @partner_uni_id)
        THROW 50002, 'This partner university already has a department with this name.', 1;

    INSERT INTO dbo.Partner_Department (name, description, partner_uni_id)
    VALUES (@name, @description, @partner_uni_id);
    SET @pdept_id = SCOPE_IDENTITY();

    PRINT 'Partner department added with pdept_id ' + CAST(@pdept_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddPartnerProgram
    @name         VARCHAR(150),
    @degree_level VARCHAR(30)  = NULL,
    @description  VARCHAR(500) = NULL,
    @pdept_id     INT,
    @field_id     INT          = NULL,
    @pprog_id     INT          = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NULLIF(LTRIM(RTRIM(@name)), '') IS NULL
        THROW 50001, 'Partner program name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Department WHERE pdept_id = @pdept_id)
        THROW 50003, 'The partner department does not exist.', 1;
    IF @field_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Field WHERE field_id = @field_id)
        THROW 50003, 'The field does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Partner_Program WHERE name = @name AND pdept_id = @pdept_id)
        THROW 50002, 'This partner department already has a program with this name.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.Partner_Program (name, degree_level, description, pdept_id)
        VALUES (@name, @degree_level, @description, @pdept_id);
        SET @pprog_id = SCOPE_IDENTITY();

        IF @field_id IS NOT NULL
            INSERT INTO dbo.Partner_Program_Field (pprog_id, field_id)
            VALUES (@pprog_id, @field_id);

        COMMIT TRANSACTION;

        PRINT 'Partner program added with pprog_id ' + CAST(@pprog_id AS VARCHAR(10)) + '.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SET @pprog_id = NULL;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER FUNCTION dbo.GetUserStatsByRole ()
RETURNS TABLE
AS
RETURN
(
    SELECT 'Student' AS role,
           COUNT(*) AS total_users,
           COUNT(CASE WHEN p.account_status = 'Active'    THEN 1 END) AS active_users,
           COUNT(CASE WHEN p.account_status = 'Inactive'  THEN 1 END) AS inactive_users,
           COUNT(CASE WHEN p.account_status = 'Suspended' THEN 1 END) AS suspended_users
    FROM dbo.Student x JOIN dbo.Person p ON p.person_id = x.person_id
    UNION ALL
    SELECT 'GIU Academic',
           COUNT(*),
           COUNT(CASE WHEN p.account_status = 'Active'    THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Inactive'  THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Suspended' THEN 1 END)
    FROM dbo.GIU_Academic x JOIN dbo.Person p ON p.person_id = x.person_id
    UNION ALL
    SELECT 'Partner Professor',
           COUNT(*),
           COUNT(CASE WHEN p.account_status = 'Active'    THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Inactive'  THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Suspended' THEN 1 END)
    FROM dbo.Partner_Professor x JOIN dbo.Person p ON p.person_id = x.person_id
    UNION ALL
    SELECT 'Company Representative',
           COUNT(*),
           COUNT(CASE WHEN p.account_status = 'Active'    THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Inactive'  THEN 1 END),
           COUNT(CASE WHEN p.account_status = 'Suspended' THEN 1 END)
    FROM dbo.Company_Rep x JOIN dbo.Person p ON p.person_id = x.person_id
);
GO

CREATE OR ALTER PROCEDURE dbo.SendNotification
    @recipient_id INT,
    @message      VARCHAR(500),
    @category     VARCHAR(30) = NULL,
    @urgency      VARCHAR(20) = 'Normal',
    @notif_id     INT         = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @recipient_id)
        THROW 50003, 'The recipient does not exist.', 1;
    IF NULLIF(LTRIM(RTRIM(@message)), '') IS NULL
        THROW 50001, 'The notification message cannot be empty.', 1;

    INSERT INTO dbo.Notification (message, category, urgency, recipient_id)
    VALUES (@message, @category, ISNULL(@urgency, 'Normal'), @recipient_id);
    SET @notif_id = SCOPE_IDENTITY();

    PRINT 'Notification sent with notif_id ' + CAST(@notif_id AS VARCHAR(10)) + '.';
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyNotifications (@recipient_id INT, @unread_only BIT)
RETURNS TABLE
AS
RETURN
(
    SELECT n.notif_id,
           n.message,
           n.[timestamp],
           n.category,
           n.urgency,
           n.read_status
    FROM dbo.Notification n
    WHERE n.recipient_id = @recipient_id
      AND (ISNULL(@unread_only, 0) = 0 OR n.read_status = 0)
);
GO

CREATE OR ALTER FUNCTION dbo.GetUnreadCount (@recipient_id INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT COUNT(*)
            FROM dbo.Notification
            WHERE recipient_id = @recipient_id
              AND read_status = 0);
END;
GO

CREATE OR ALTER PROCEDURE dbo.MarkNotificationRead
    @notif_id     INT,
    @recipient_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Notification WHERE notif_id = @notif_id)
        THROW 50003, 'The notification does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Notification
                   WHERE notif_id = @notif_id AND recipient_id = @recipient_id)
        THROW 50005, 'This notification belongs to another person.', 1;

    UPDATE dbo.Notification
    SET read_status = 1
    WHERE notif_id = @notif_id
      AND recipient_id = @recipient_id;

    PRINT 'Notification marked as read.';
END;
GO

CREATE OR ALTER PROCEDURE dbo.MarkAllNotificationsRead
    @recipient_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @marked INT;

    IF NOT EXISTS (SELECT 1 FROM dbo.Person WHERE person_id = @recipient_id)
        THROW 50003, 'The person does not exist.', 1;

    UPDATE dbo.Notification
    SET read_status = 1
    WHERE recipient_id = @recipient_id
      AND read_status = 0;

    SET @marked = @@ROWCOUNT;

    PRINT CAST(@marked AS VARCHAR(10)) + ' notification(s) marked as read.';
    SELECT @marked AS notifications_marked_read;
END;
GO

GO

CREATE OR ALTER PROCEDURE dbo.CreateMobilityAgreement
    @title VARCHAR(200),
    @scope VARCHAR(500),
    @start_date DATE,
    @end_date DATE,
    @partner_uni_id INT,
    @coordinator_id INT,
    @exchange_terms VARCHAR(500),
    @double_degree_terms VARCHAR(500),
    @seat_quota INT,
    @tuition_arrangement VARCHAR(300)
AS
BEGIN
    IF @title IS NULL OR @start_date IS NULL OR @end_date IS NULL
       OR @partner_uni_id IS NULL OR @coordinator_id IS NULL
    BEGIN
        PRINT 'Error: Required inputs cannot be null.'
        RETURN
    END

    IF @end_date < @start_date
    BEGIN
        PRINT 'Error: End date cannot be before start date.'
        RETURN
    END

    IF @seat_quota IS NOT NULL AND @seat_quota < 0
    BEGIN
        PRINT 'Error: Seat quota cannot be negative.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_University WHERE uni_id = @partner_uni_id)
    BEGIN
        PRINT 'Error: Partner university not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @coordinator_id)
    BEGIN
        PRINT 'Error: Coordinator not found.'
        RETURN
    END

    DECLARE @agreement_id INT

    BEGIN TRY
        BEGIN TRANSACTION

        INSERT INTO dbo.Cooperation_Agreement
            (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
        VALUES
            (@title, @scope, @start_date, @end_date, 'Active', @partner_uni_id, @coordinator_id)

        SET @agreement_id = SCOPE_IDENTITY()

        INSERT INTO dbo.Mobility_Agreement
            (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement)
        VALUES
            (@agreement_id, @exchange_terms, @double_degree_terms, @seat_quota, @tuition_arrangement)

        COMMIT TRANSACTION

        PRINT 'Mobility agreement created successfully.'
        SELECT @agreement_id AS agreement_id
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION
        PRINT 'Error: ' + ERROR_MESSAGE()
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.CreateResearchAgreement
    @title VARCHAR(200),
    @scope VARCHAR(500),
    @start_date DATE,
    @end_date DATE,
    @partner_uni_id INT,
    @coordinator_id INT,
    @ip_terms VARCHAR(500),
    @funding_framework VARCHAR(300)
AS
BEGIN
    IF @title IS NULL OR @start_date IS NULL OR @end_date IS NULL
       OR @partner_uni_id IS NULL OR @coordinator_id IS NULL
    BEGIN
        PRINT 'Error: Required inputs cannot be null.'
        RETURN
    END

    IF @end_date < @start_date
    BEGIN
        PRINT 'Error: End date cannot be before start date.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_University WHERE uni_id = @partner_uni_id)
    BEGIN
        PRINT 'Error: Partner university not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @coordinator_id)
    BEGIN
        PRINT 'Error: Coordinator not found.'
        RETURN
    END

    DECLARE @agreement_id INT

    BEGIN TRY
        BEGIN TRANSACTION

        INSERT INTO dbo.Cooperation_Agreement
            (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
        VALUES
            (@title, @scope, @start_date, @end_date, 'Active', @partner_uni_id, @coordinator_id)

        SET @agreement_id = SCOPE_IDENTITY()

        INSERT INTO dbo.Research_Agreement
            (agreement_id, ip_terms, funding_framework)
        VALUES
            (@agreement_id, @ip_terms, @funding_framework)

        COMMIT TRANSACTION

        PRINT 'Research agreement created successfully.'
        SELECT @agreement_id AS agreement_id
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION
        PRINT 'Error: ' + ERROR_MESSAGE()
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.CreateGeneralMoU
    @title VARCHAR(200),
    @scope VARCHAR(500),
    @start_date DATE,
    @end_date DATE,
    @partner_uni_id INT,
    @coordinator_id INT,
    @intent VARCHAR(500),
    @collab_scope VARCHAR(500),
    @renewal_terms VARCHAR(300)
AS
BEGIN
    IF @title IS NULL OR @start_date IS NULL OR @end_date IS NULL
       OR @partner_uni_id IS NULL OR @coordinator_id IS NULL
    BEGIN
        PRINT 'Error: Required inputs cannot be null.'
        RETURN
    END

    IF @end_date < @start_date
    BEGIN
        PRINT 'Error: End date cannot be before start date.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_University WHERE uni_id = @partner_uni_id)
    BEGIN
        PRINT 'Error: Partner university not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @coordinator_id)
    BEGIN
        PRINT 'Error: Coordinator not found.'
        RETURN
    END

    DECLARE @agreement_id INT

    BEGIN TRY
        BEGIN TRANSACTION

        INSERT INTO dbo.Cooperation_Agreement
            (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
        VALUES
            (@title, @scope, @start_date, @end_date, 'Active', @partner_uni_id, @coordinator_id)

        SET @agreement_id = SCOPE_IDENTITY()

        INSERT INTO dbo.General_MoU
            (agreement_id, intent, collab_scope, renewal_terms)
        VALUES
            (@agreement_id, @intent, @collab_scope, @renewal_terms)

        COMMIT TRANSACTION

        PRINT 'General MoU created successfully.'
        SELECT @agreement_id AS agreement_id
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION
        PRINT 'Error: ' + ERROR_MESSAGE()
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementProgram
    @agreement_id INT,
    @program_id INT
AS
BEGIN
    IF @agreement_id IS NULL OR @program_id IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Mobility_Agreement WHERE agreement_id = @agreement_id)
    BEGIN
        PRINT 'Error: Mobility agreement not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Program WHERE program_id = @program_id)
    BEGIN
        PRINT 'Error: Program not found.'
        RETURN
    END

    IF EXISTS (SELECT 1 FROM dbo.Mob_Agr_Program WHERE agreement_id = @agreement_id AND program_id = @program_id)
    BEGIN
        PRINT 'Error: Program already added to this agreement.'
        RETURN
    END

    INSERT INTO dbo.Mob_Agr_Program (agreement_id, program_id)
    VALUES (@agreement_id, @program_id)

    PRINT 'Program added to the mobility agreement.'
END
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementSemester
    @agreement_id INT,
    @semester VARCHAR(30)
AS
BEGIN
    IF @agreement_id IS NULL OR @semester IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Mobility_Agreement WHERE agreement_id = @agreement_id)
    BEGIN
        PRINT 'Error: Mobility agreement not found.'
        RETURN
    END

    IF EXISTS (SELECT 1 FROM dbo.Mob_Agr_Semester WHERE agreement_id = @agreement_id AND semester = @semester)
    BEGIN
        PRINT 'Error: Semester already added to this agreement.'
        RETURN
    END

    INSERT INTO dbo.Mob_Agr_Semester (agreement_id, semester)
    VALUES (@agreement_id, @semester)

    PRINT 'Semester added to the mobility agreement.'
END
GO

CREATE OR ALTER PROCEDURE dbo.AddAgreementResearchArea
    @agreement_id INT,
    @area_id INT
AS
BEGIN
    IF @agreement_id IS NULL OR @area_id IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Research_Agreement WHERE agreement_id = @agreement_id)
    BEGIN
        PRINT 'Error: Research agreement not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Research_Area WHERE area_id = @area_id)
    BEGIN
        PRINT 'Error: Research area not found.'
        RETURN
    END

    IF EXISTS (SELECT 1 FROM dbo.Res_Agr_Area WHERE agreement_id = @agreement_id AND area_id = @area_id)
    BEGIN
        PRINT 'Error: Research area already added to this agreement.'
        RETURN
    END

    INSERT INTO dbo.Res_Agr_Area (agreement_id, area_id)
    VALUES (@agreement_id, @area_id)

    PRINT 'Research area added to the research agreement.'
END
GO

CREATE OR ALTER PROCEDURE dbo.UpdateAgreementStatus
    @agreement_id INT,
    @status VARCHAR(30)
AS
BEGIN
    IF @agreement_id IS NULL OR @status IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Cooperation_Agreement WHERE agreement_id = @agreement_id)
    BEGIN
        PRINT 'Error: Agreement not found.'
        RETURN
    END

    IF @status NOT IN ('Active', 'Expired', 'Terminated')
    BEGIN
        PRINT 'Error: Invalid status.'
        RETURN
    END

    UPDATE dbo.Cooperation_Agreement
    SET status = @status
    WHERE agreement_id = @agreement_id

    PRINT 'Agreement status updated.'
END
GO

CREATE OR ALTER FUNCTION dbo.GetExpiringAgreements
(
    @days_ahead INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        ca.agreement_id,
        ca.title AS agreement,
        u.name AS partner_university,
        CASE
            WHEN ma.agreement_id IS NOT NULL THEN 'Mobility Agreement'
            WHEN ra.agreement_id IS NOT NULL THEN 'Research Agreement'
            WHEN gm.agreement_id IS NOT NULL THEN 'General MoU'
            ELSE 'Cooperation Agreement'
        END AS type,
        ca.end_date,
        DATEDIFF(DAY, CAST(GETDATE() AS DATE), ca.end_date) AS days_remaining
    FROM dbo.Cooperation_Agreement ca
    INNER JOIN dbo.University u
        ON ca.partner_uni_id = u.uni_id
    LEFT OUTER JOIN dbo.Mobility_Agreement ma
        ON ca.agreement_id = ma.agreement_id
    LEFT OUTER JOIN dbo.Research_Agreement ra
        ON ca.agreement_id = ra.agreement_id
    LEFT OUTER JOIN dbo.General_MoU gm
        ON ca.agreement_id = gm.agreement_id
    WHERE ca.status = 'Active'
      AND ca.end_date >= CAST(GETDATE() AS DATE)
      AND DATEDIFF(DAY, CAST(GETDATE() AS DATE), ca.end_date) <= @days_ahead
)
GO

CREATE OR ALTER FUNCTION dbo.ViewPartnerHistory
(
    @partner_uni_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        ca.agreement_id,
        ca.title AS agreement_title,
        CASE
            WHEN ma.agreement_id IS NOT NULL THEN 'Mobility Agreement'
            WHEN ra.agreement_id IS NOT NULL THEN 'Research Agreement'
            WHEN gm.agreement_id IS NOT NULL THEN 'General MoU'
            ELSE 'Agreement'
        END AS item_type,
        ca.title AS item_title,
        ca.start_date,
        ca.end_date,
        ca.status
    FROM dbo.Cooperation_Agreement ca
    LEFT OUTER JOIN dbo.Mobility_Agreement ma ON ca.agreement_id = ma.agreement_id
    LEFT OUTER JOIN dbo.Research_Agreement ra ON ca.agreement_id = ra.agreement_id
    LEFT OUTER JOIN dbo.General_MoU gm ON ca.agreement_id = gm.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT
        ca.agreement_id,
        ca.title AS agreement_title,
        'Opportunity' AS item_type,
        o.title AS item_title,
        o.app_open_date AS start_date,
        o.app_close_date AS end_date,
        o.status
    FROM dbo.Cooperation_Agreement ca
    INNER JOIN dbo.Opportunity o ON o.agreement_id = ca.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT
        ca.agreement_id,
        ca.title AS agreement_title,
        'Professor Visit' AS item_type,
        pv.purpose AS item_title,
        pv.start_date,
        pv.end_date,
        pv.status
    FROM dbo.Cooperation_Agreement ca
    INNER JOIN dbo.Professor_Visit pv ON pv.agreement_id = ca.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id

    UNION ALL

    SELECT
        ca.agreement_id,
        ca.title AS agreement_title,
        'Research Project' AS item_type,
        rp.title AS item_title,
        rp.start_date,
        rp.end_date,
        rp.status
    FROM dbo.Cooperation_Agreement ca
    INNER JOIN dbo.Research_Project rp ON rp.res_agreement_id = ca.agreement_id
    WHERE ca.partner_uni_id = @partner_uni_id
)
GO

CREATE OR ALTER FUNCTION dbo.GetAgreementSeatUsage
(
    @agreement_id INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @quota INT
    DECLARE @accepted_count INT
    DECLARE @usage DECIMAL(5,2)

    SELECT @quota = seat_quota
    FROM dbo.Mobility_Agreement
    WHERE agreement_id = @agreement_id

    IF NOT EXISTS (SELECT 1 FROM dbo.Mobility_Agreement WHERE agreement_id = @agreement_id)
        RETURN NULL

    IF @quota IS NULL OR @quota = 0
        SET @usage = 0.00
    ELSE
    BEGIN
        SELECT @accepted_count = COUNT(DISTINCT a.app_id)
        FROM dbo.Opportunity o
        INNER JOIN dbo.Application a ON a.opp_id = o.opp_id
        WHERE o.agreement_id = @agreement_id
          AND o.type = 'Mobility Program'
          AND a.status = 'Accepted'

        SET @usage = CAST((@accepted_count * 100.0) / @quota AS DECIMAL(5,2))
    END

    RETURN @usage
END
GO

CREATE OR ALTER PROCEDURE dbo.ScheduleProfessorVisit
    @partner_prof_id INT,
    @host_faculty_id INT,
    @coordinator_id INT,
    @agreement_id INT,
    @start_date DATE,
    @end_date DATE,
    @purpose VARCHAR(300),
    @travel_arr VARCHAR(300),
    @accommodation_arr VARCHAR(300)
AS
BEGIN
    IF @partner_prof_id IS NULL OR @host_faculty_id IS NULL OR @coordinator_id IS NULL
       OR @start_date IS NULL OR @end_date IS NULL
    BEGIN
        PRINT 'Error: Required inputs cannot be null.'
        RETURN
    END

    IF @end_date < @start_date
    BEGIN
        PRINT 'Error: End date cannot be before start date.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @partner_prof_id)
    BEGIN
        PRINT 'Error: Partner professor not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Faculty WHERE faculty_id = @host_faculty_id)
    BEGIN
        PRINT 'Error: Host faculty not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @coordinator_id)
    BEGIN
        PRINT 'Error: Coordinator not found.'
        RETURN
    END

    IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Cooperation_Agreement WHERE agreement_id = @agreement_id)
    BEGIN
        PRINT 'Error: Agreement not found.'
        RETURN
    END

    IF @agreement_id IS NOT NULL
       AND NOT EXISTS (SELECT 1
                       FROM dbo.Cooperation_Agreement ca
                       INNER JOIN dbo.Partner_Professor pp ON pp.person_id = @partner_prof_id
                       INNER JOIN dbo.Partner_Department pd ON pd.pdept_id = pp.pdept_id
                       WHERE ca.agreement_id = @agreement_id
                         AND ca.status = 'Active'
                         AND ca.partner_uni_id = pd.partner_uni_id)
    BEGIN
        PRINT 'Error: Agreement must be active and belong to the professor''s university.'
        RETURN
    END

    INSERT INTO dbo.Professor_Visit
        (start_date, end_date, purpose, travel_arr, accommodation_arr, status,
         follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
    VALUES
        (@start_date, @end_date, @purpose, @travel_arr, @accommodation_arr, 'Planned',
         NULL, @partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id)

    DECLARE @visit_id INT
    SET @visit_id = SCOPE_IDENTITY()

    PRINT 'Professor visit scheduled successfully.'
    SELECT @visit_id AS visit_id
END
GO

CREATE OR ALTER PROCEDURE dbo.AddAgendaItem
    @visit_id INT,
    @activity_type VARCHAR(30),
    @title VARCHAR(200),
    @date_time DATETIME,
    @location VARCHAR(100),
    @audience VARCHAR(100)
AS
BEGIN
    IF @visit_id IS NULL OR @title IS NULL
    BEGIN
        PRINT 'Error: Visit ID and title cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Professor_Visit WHERE visit_id = @visit_id)
    BEGIN
        PRINT 'Error: Visit not found.'
        RETURN
    END

    DECLARE @next_seq INT
    IF EXISTS (SELECT 1 FROM dbo.Agenda_Item WHERE visit_id = @visit_id)
    BEGIN
        SELECT @next_seq = MAX(seq_no) + 1
        FROM dbo.Agenda_Item
        WHERE visit_id = @visit_id
    END
    ELSE
    BEGIN
        SET @next_seq = 1
    END

    INSERT INTO dbo.Agenda_Item
        (visit_id, seq_no, activity_type, title, date_time, location, audience)
    VALUES
        (@visit_id, @next_seq, @activity_type, @title, @date_time, @location, @audience)

    PRINT 'Agenda item added with seq_no ' + CAST(@next_seq AS VARCHAR(10)) + '.'
    SELECT @next_seq AS seq_no
END
GO

CREATE OR ALTER PROCEDURE dbo.NotifyVisitAgenda
    @visit_id INT
AS
BEGIN
    IF @visit_id IS NULL
    BEGIN
        PRINT 'Error: Visit ID cannot be null.'
        RETURN
    END

    DECLARE @prof_id INT
    DECLARE @coord_id INT
    DECLARE @item_count INT

    SELECT
        @prof_id = partner_prof_id,
        @coord_id = coordinator_id
    FROM dbo.Professor_Visit
    WHERE visit_id = @visit_id

    IF @prof_id IS NULL
    BEGIN
        PRINT 'Error: Visit not found.'
        RETURN
    END

    SELECT @item_count = COUNT(*)
    FROM dbo.Agenda_Item
    WHERE visit_id = @visit_id

    DECLARE @msg VARCHAR(500)
    SET @msg = 'Agenda for visit #' + CAST(@visit_id AS VARCHAR(10))
             + ' has been published with ' + CAST(@item_count AS VARCHAR(10)) + ' item(s).'

    DECLARE @sent INT = 0

    BEGIN TRY
        EXEC dbo.SendNotification @prof_id, @msg, 'Visit', 'Normal'
        SET @sent = @sent + 1
    END TRY
    BEGIN CATCH
        PRINT 'Error: could not notify the visiting professor: ' + ERROR_MESSAGE()
    END CATCH

    BEGIN TRY
        EXEC dbo.SendNotification @coord_id, @msg, 'Visit', 'Normal'
        SET @sent = @sent + 1
    END TRY
    BEGIN CATCH
        PRINT 'Error: could not notify the visit coordinator: ' + ERROR_MESSAGE()
    END CATCH

    PRINT 'Visit agenda notification sent to ' + CAST(@sent AS VARCHAR(10)) + ' recipient(s).'
END
GO

CREATE OR ALTER PROCEDURE dbo.UpdateVisitStatus
    @visit_id INT,
    @status VARCHAR(30)
AS
BEGIN
    IF @visit_id IS NULL OR @status IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Professor_Visit WHERE visit_id = @visit_id)
    BEGIN
        PRINT 'Error: Visit not found.'
        RETURN
    END

    IF @status NOT IN ('Requested', 'Planned', 'Ongoing', 'Completed', 'Cancelled')
    BEGIN
        PRINT 'Error: Invalid visit status.'
        RETURN
    END

    UPDATE dbo.Professor_Visit
    SET status = @status
    WHERE visit_id = @visit_id

    PRINT 'Visit status updated.'
END
GO

CREATE OR ALTER PROCEDURE dbo.CompleteProfessorVisit
    @visit_id INT,
    @follow_up_report VARCHAR(1000)
AS
BEGIN
    IF @visit_id IS NULL OR @follow_up_report IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Professor_Visit WHERE visit_id = @visit_id)
    BEGIN
        PRINT 'Error: Visit not found.'
        RETURN
    END

    IF EXISTS (SELECT 1 FROM dbo.Professor_Visit WHERE visit_id = @visit_id AND status IN ('Completed', 'Cancelled'))
    BEGIN
        PRINT 'Error: Visit is already completed or cancelled.'
        RETURN
    END

    UPDATE dbo.Professor_Visit
    SET status = 'Completed',
        follow_up_report = @follow_up_report
    WHERE visit_id = @visit_id

    PRINT 'Visit completed and follow-up report saved.'
END
GO

CREATE OR ALTER PROCEDURE dbo.AddVisitOutcome
    @visit_id INT,
    @outcome VARCHAR(200)
AS
BEGIN
    IF @visit_id IS NULL OR @outcome IS NULL
    BEGIN
        PRINT 'Error: Inputs cannot be null.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Professor_Visit WHERE visit_id = @visit_id)
    BEGIN
        PRINT 'Error: Visit not found.'
        RETURN
    END

    IF EXISTS (SELECT 1 FROM dbo.Visit_Outcome WHERE visit_id = @visit_id AND outcome = @outcome)
    BEGIN
        PRINT 'Error: Outcome already recorded for this visit.'
        RETURN
    END

    INSERT INTO dbo.Visit_Outcome (visit_id, outcome)
    VALUES (@visit_id, @outcome)

    PRINT 'Visit outcome recorded.'
END
GO

CREATE OR ALTER FUNCTION dbo.ViewVisitsInPeriod
(
    @start_date DATE,
    @end_date DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pv.visit_id,
        p.full_name AS professor,
        u.name AS university,
        f.name AS host_faculty,
        pv.start_date,
        pv.end_date,
        pv.status,
        COUNT(ai.seq_no) AS agenda_items
    FROM dbo.Professor_Visit pv
    INNER JOIN dbo.Partner_Professor pp ON pv.partner_prof_id = pp.person_id
    INNER JOIN dbo.Person p ON pp.person_id = p.person_id
    INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id
    INNER JOIN dbo.University u ON pd.partner_uni_id = u.uni_id
    INNER JOIN dbo.Faculty f ON pv.host_faculty_id = f.faculty_id
    LEFT OUTER JOIN dbo.Agenda_Item ai ON pv.visit_id = ai.visit_id
    WHERE pv.start_date <= @end_date
      AND pv.end_date >= @start_date
    GROUP BY pv.visit_id, p.full_name, u.name, f.name, pv.start_date, pv.end_date, pv.status
)
GO

CREATE OR ALTER FUNCTION dbo.ViewMyCoordinatedVisits
(
    @coordinator_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pv.visit_id,
        p.full_name AS visiting_professor,
        pv.start_date,
        pv.end_date,
        pv.status,
        COUNT(ai.seq_no) AS agenda_items
    FROM dbo.Professor_Visit pv
    INNER JOIN dbo.Person p ON pv.partner_prof_id = p.person_id
    LEFT OUTER JOIN dbo.Agenda_Item ai ON pv.visit_id = ai.visit_id
    WHERE pv.coordinator_id = @coordinator_id
    GROUP BY pv.visit_id, p.full_name, pv.start_date, pv.end_date, pv.status
)
GO

CREATE OR ALTER PROCEDURE dbo.RequestVisit
    @partner_prof_id INT,
    @agreement_id INT,
    @host_faculty_id INT,
    @start_date DATE,
    @end_date DATE,
    @purpose VARCHAR(300)
AS
BEGIN
    IF @partner_prof_id IS NULL OR @agreement_id IS NULL OR @host_faculty_id IS NULL
       OR @start_date IS NULL OR @end_date IS NULL
    BEGIN
        PRINT 'Error: Required inputs cannot be null.'
        RETURN
    END

    IF @end_date < @start_date
    BEGIN
        PRINT 'Error: End date cannot be before start date.'
        RETURN
    END

    DECLARE @prof_uni_id INT
    SELECT @prof_uni_id = pd.partner_uni_id
    FROM dbo.Partner_Professor pp
    INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id
    WHERE pp.person_id = @partner_prof_id

    IF @prof_uni_id IS NULL
    BEGIN
        PRINT 'Error: Partner professor not found.'
        RETURN
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Faculty WHERE faculty_id = @host_faculty_id)
    BEGIN
        PRINT 'Error: Host faculty not found.'
        RETURN
    END

    DECLARE @coordinator_id INT
    DECLARE @agr_uni_id INT
    DECLARE @agr_status VARCHAR(30)

    SELECT
        @coordinator_id = coordinator_id,
        @agr_uni_id = partner_uni_id,
        @agr_status = status
    FROM dbo.Cooperation_Agreement
    WHERE agreement_id = @agreement_id

    IF @coordinator_id IS NULL
    BEGIN
        PRINT 'Error: Agreement not found.'
        RETURN
    END

    IF @agr_status <> 'Active'
    BEGIN
        PRINT 'Error: Agreement is not active.'
        RETURN
    END

    IF @agr_uni_id <> @prof_uni_id
    BEGIN
        PRINT 'Error: Agreement does not belong to the professor university.'
        RETURN
    END

    INSERT INTO dbo.Professor_Visit
        (start_date, end_date, purpose, travel_arr, accommodation_arr, status,
         follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
    VALUES
        (@start_date, @end_date, @purpose, 'To be arranged', 'To be arranged', 'Requested',
         NULL, @partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id)

    DECLARE @visit_id INT
    SET @visit_id = SCOPE_IDENTITY()

    PRINT 'Visit requested successfully.'
    SELECT @visit_id AS visit_id
END
GO

CREATE OR ALTER FUNCTION dbo.ViewVisitAgenda
(
    @visit_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        seq_no,
        activity_type,
        title,
        date_time,
        location,
        audience
    FROM dbo.Agenda_Item
    WHERE visit_id = @visit_id
)
GO

CREATE OR ALTER FUNCTION dbo.ViewMyUniversityPrograms
(
    @partner_prof_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pd.name AS department,
        pprog.name AS program,
        pprog.degree_level,
        f.name AS field
    FROM dbo.Partner_Professor pp
    INNER JOIN dbo.Partner_Department my_pd ON pp.pdept_id = my_pd.pdept_id
    INNER JOIN dbo.Partner_Department pd ON pd.partner_uni_id = my_pd.partner_uni_id
    INNER JOIN dbo.Partner_Program pprog ON pprog.pdept_id = pd.pdept_id
    LEFT OUTER JOIN dbo.Partner_Program_Field ppf ON ppf.pprog_id = pprog.pprog_id
    LEFT OUTER JOIN dbo.Field f ON f.field_id = ppf.field_id
    WHERE pp.person_id = @partner_prof_id
)
GO

CREATE OR ALTER FUNCTION dbo.GetFacultyDashboard
(
    @faculty_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        f.faculty_id,
        f.name AS faculty_name,
        (
            SELECT COUNT(DISTINCT s.person_id)
            FROM dbo.Student s
            INNER JOIN dbo.Program pr ON s.program_id = pr.program_id
            INNER JOIN dbo.Department d ON pr.dept_id = d.dept_id
            WHERE d.faculty_id = f.faculty_id
        ) AS num_students,
        (
            SELECT COUNT(DISTINCT a.app_id)
            FROM dbo.Application a
            INNER JOIN dbo.Student s ON a.student_id = s.person_id
            INNER JOIN dbo.Program pr ON s.program_id = pr.program_id
            INNER JOIN dbo.Department d ON pr.dept_id = d.dept_id
            WHERE d.faculty_id = f.faculty_id
        ) AS num_applications,
        (
            SELECT COUNT(DISTINCT a.app_id)
            FROM dbo.Application a
            INNER JOIN dbo.Student s ON a.student_id = s.person_id
            INNER JOIN dbo.Program pr ON s.program_id = pr.program_id
            INNER JOIN dbo.Department d ON pr.dept_id = d.dept_id
            WHERE d.faculty_id = f.faculty_id
              AND a.status = 'Accepted'
        ) AS accepted_applications,
        (
            SELECT COUNT(DISTINCT pt.part_id)
            FROM dbo.Participation pt
            INNER JOIN dbo.Application a ON pt.app_id = a.app_id
            INNER JOIN dbo.Student s ON a.student_id = s.person_id
            INNER JOIN dbo.Program pr ON s.program_id = pr.program_id
            INNER JOIN dbo.Department d ON pr.dept_id = d.dept_id
            WHERE d.faculty_id = f.faculty_id
              AND pt.status = 'Ongoing'
        ) AS active_participations,
        (
            SELECT COUNT(*)
            FROM dbo.Professor_Visit pv
            WHERE pv.host_faculty_id = f.faculty_id
        ) AS professor_visits,
        (
            SELECT COUNT(DISTINCT gp.project_id)
            FROM dbo.GIU_Participates gp
            INNER JOIN dbo.GIU_Academic ga ON gp.academic_id = ga.person_id
            INNER JOIN dbo.Department d ON ga.dept_id = d.dept_id
            WHERE d.faculty_id = f.faculty_id
        ) AS research_projects
    FROM dbo.Faculty f
    WHERE f.faculty_id = @faculty_id
)
GO

CREATE OR ALTER FUNCTION dbo.GetPartnerDashboard()
RETURNS TABLE
AS
RETURN
(
    SELECT
        pu.uni_id,
        u.name AS partner_university,
        pu.partnership_status,
        (
            SELECT COUNT(*)
            FROM dbo.Cooperation_Agreement ca
            WHERE ca.partner_uni_id = pu.uni_id
              AND ca.status = 'Active'
        ) AS active_agreements,
        (
            SELECT COUNT(*)
            FROM dbo.Opportunity o
            INNER JOIN dbo.Cooperation_Agreement ca ON o.agreement_id = ca.agreement_id
            WHERE ca.partner_uni_id = pu.uni_id
        ) AS opportunities,
        (
            SELECT COUNT(DISTINCT a.student_id)
            FROM dbo.Application a
            INNER JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
            INNER JOIN dbo.Cooperation_Agreement ca ON o.agreement_id = ca.agreement_id
            WHERE ca.partner_uni_id = pu.uni_id
              AND a.status = 'Accepted'
        ) AS accepted_students,
        (
            SELECT COUNT(DISTINCT pv.visit_id)
            FROM dbo.Professor_Visit pv
            INNER JOIN dbo.Partner_Professor pp ON pv.partner_prof_id = pp.person_id
            INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id
            WHERE pd.partner_uni_id = pu.uni_id
        ) AS visits,
        (
            SELECT COUNT(DISTINCT rp.project_id)
            FROM dbo.Research_Project rp
            INNER JOIN dbo.Cooperation_Agreement ca ON rp.res_agreement_id = ca.agreement_id
            WHERE ca.partner_uni_id = pu.uni_id
        ) AS research_projects
    FROM dbo.Partner_University pu
    INNER JOIN dbo.University u ON pu.uni_id = u.uni_id
)
GO

CREATE OR ALTER FUNCTION dbo.GetTopPartners
(
    @top_n INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (CASE WHEN @top_n IS NULL OR @top_n < 0 THEN 0 ELSE @top_n END)
        pu.uni_id,
        u.name AS partner_university,
        u.country,
        COUNT(DISTINCT a.student_id) AS accepted_students
    FROM dbo.Partner_University pu
    INNER JOIN dbo.University u ON pu.uni_id = u.uni_id
    LEFT OUTER JOIN dbo.Cooperation_Agreement ca ON ca.partner_uni_id = pu.uni_id
    LEFT OUTER JOIN dbo.Opportunity o ON o.agreement_id = ca.agreement_id
    LEFT OUTER JOIN dbo.Application a ON a.opp_id = o.opp_id AND a.status = 'Accepted'
    GROUP BY pu.uni_id, u.name, u.country
    ORDER BY accepted_students DESC, u.name ASC
)
GO

CREATE OR ALTER FUNCTION dbo.RankPartnersByActivity()
RETURNS TABLE
AS
RETURN
(
    SELECT
        pu.uni_id,
        u.name AS partner_university,
        (
            (SELECT COUNT(*) FROM dbo.Cooperation_Agreement ca WHERE ca.partner_uni_id = pu.uni_id)
            + (SELECT COUNT(*) FROM dbo.Opportunity o INNER JOIN dbo.Cooperation_Agreement ca ON o.agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu.uni_id)
            + (SELECT COUNT(*) FROM dbo.Professor_Visit pv INNER JOIN dbo.Partner_Professor pp ON pv.partner_prof_id = pp.person_id INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id WHERE pd.partner_uni_id = pu.uni_id)
            + (SELECT COUNT(*) FROM dbo.Research_Project rp INNER JOIN dbo.Cooperation_Agreement ca ON rp.res_agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu.uni_id)
        ) AS total_activities,
        1 + (
            SELECT COUNT(*)
            FROM dbo.Partner_University pu2
            WHERE (
                (SELECT COUNT(*) FROM dbo.Cooperation_Agreement ca WHERE ca.partner_uni_id = pu2.uni_id)
                + (SELECT COUNT(*) FROM dbo.Opportunity o INNER JOIN dbo.Cooperation_Agreement ca ON o.agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu2.uni_id)
                + (SELECT COUNT(*) FROM dbo.Professor_Visit pv INNER JOIN dbo.Partner_Professor pp ON pv.partner_prof_id = pp.person_id INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id WHERE pd.partner_uni_id = pu2.uni_id)
                + (SELECT COUNT(*) FROM dbo.Research_Project rp INNER JOIN dbo.Cooperation_Agreement ca ON rp.res_agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu2.uni_id)
            ) > (
                (SELECT COUNT(*) FROM dbo.Cooperation_Agreement ca WHERE ca.partner_uni_id = pu.uni_id)
                + (SELECT COUNT(*) FROM dbo.Opportunity o INNER JOIN dbo.Cooperation_Agreement ca ON o.agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu.uni_id)
                + (SELECT COUNT(*) FROM dbo.Professor_Visit pv INNER JOIN dbo.Partner_Professor pp ON pv.partner_prof_id = pp.person_id INNER JOIN dbo.Partner_Department pd ON pp.pdept_id = pd.pdept_id WHERE pd.partner_uni_id = pu.uni_id)
                + (SELECT COUNT(*) FROM dbo.Research_Project rp INNER JOIN dbo.Cooperation_Agreement ca ON rp.res_agreement_id = ca.agreement_id WHERE ca.partner_uni_id = pu.uni_id)
            )
        ) AS [rank]
    FROM dbo.Partner_University pu
    INNER JOIN dbo.University u ON pu.uni_id = u.uni_id
)
GO

CREATE OR ALTER FUNCTION dbo.GetMobilityTrend()
RETURNS TABLE
AS
RETURN
(
    SELECT
        curr.mobility_year AS [year],
        curr.num_mobilities,
        curr.num_mobilities - prev.num_mobilities AS change_from_previous_year
    FROM (
        SELECT YEAR(p.start_date) AS mobility_year, COUNT(*) AS num_mobilities
        FROM dbo.Mobility m
        INNER JOIN dbo.Participation p ON m.part_id = p.part_id
        WHERE p.start_date IS NOT NULL
        GROUP BY YEAR(p.start_date)
    ) curr
    LEFT OUTER JOIN (
        SELECT YEAR(p.start_date) AS mobility_year, COUNT(*) AS num_mobilities
        FROM dbo.Mobility m
        INNER JOIN dbo.Participation p ON m.part_id = p.part_id
        WHERE p.start_date IS NOT NULL
        GROUP BY YEAR(p.start_date)
    ) prev
        ON curr.mobility_year = prev.mobility_year + 1
)
GO

CREATE OR ALTER PROCEDURE dbo.DeclareResearchInterest
    @academic_id INT,
    @area_id     INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @academic_id IS NULL OR @area_id IS NULL
        BEGIN
            PRINT 'DeclareResearchInterest failed: academic id and area id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @academic_id)
        BEGIN
            PRINT 'DeclareResearchInterest failed: no GIU academic with id '
                  + CAST(@academic_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Area WHERE area_id = @area_id)
        BEGIN
            PRINT 'DeclareResearchInterest failed: no research area with id '
                  + CAST(@area_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.GIU_Interest
                   WHERE academic_id = @academic_id AND area_id = @area_id)
        BEGIN
            PRINT 'DeclareResearchInterest failed: that research interest is already declared.';
            RETURN;
        END

        INSERT INTO dbo.GIU_Interest (academic_id, area_id)
        VALUES (@academic_id, @area_id);

        PRINT 'Research interest declared.';
    END TRY
    BEGIN CATCH
        PRINT 'DeclareResearchInterest failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.RemoveResearchInterest
    @academic_id INT,
    @area_id     INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @academic_id IS NULL OR @area_id IS NULL
        BEGIN
            PRINT 'RemoveResearchInterest failed: academic id and area id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Interest
                       WHERE academic_id = @academic_id AND area_id = @area_id)
        BEGIN
            PRINT 'RemoveResearchInterest failed: that research interest is not declared.';
            RETURN;
        END

        DELETE FROM dbo.GIU_Interest
        WHERE academic_id = @academic_id AND area_id = @area_id;

        PRINT 'Research interest removed.';
    END TRY
    BEGIN CATCH
        PRINT 'RemoveResearchInterest failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.ViewSupervisedTopics (@supervisor_id INT)
RETURNS @result TABLE (
    opp_id            INT          PRIMARY KEY,
    topic             VARCHAR(200),
    status            VARCHAR(30),
    co_supervisor_id  INT,
    co_supervisor     VARCHAR(150),
    capacity          INT,
    applications      INT,
    accepted_students INT
)
AS
BEGIN

    IF @supervisor_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @supervisor_id)
        RETURN;

    INSERT INTO @result (opp_id, topic, status, co_supervisor_id, co_supervisor,
                         capacity, applications, accepted_students)
    SELECT  o.opp_id,
            o.title,
            o.status,
            t.co_supervisor_id,
            cp.full_name,
            o.capacity,
            (SELECT COUNT(*) FROM dbo.Application a
              WHERE a.opp_id = o.opp_id),
            (SELECT COUNT(*) FROM dbo.Application a
              WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')
    FROM        dbo.Thesis_Topic t
    INNER JOIN  dbo.Opportunity  o  ON o.opp_id    = t.opp_id
    LEFT JOIN   dbo.Person       cp ON cp.person_id = t.co_supervisor_id
    WHERE t.supervisor_id = @supervisor_id;

    RETURN;
END
GO

CREATE OR ALTER FUNCTION dbo.FindPartnerCollaborators (@academic_id INT)
RETURNS @result TABLE (
    partner_prof_id    INT PRIMARY KEY,
    partner_professor  VARCHAR(150),
    title              VARCHAR(50),
    partner_department VARCHAR(150),
    partner_university VARCHAR(150),
    shared_areas       INT
)
AS
BEGIN
    IF @academic_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @academic_id)
        RETURN;

    INSERT INTO @result (partner_prof_id, partner_professor, title,
                         partner_department, partner_university, shared_areas)
    SELECT      pp.person_id,
                p.full_name,
                pp.title,
                pd.name,
                u.name,
                COUNT(*)
    FROM        dbo.PP_Interest        ppi
    INNER JOIN  dbo.GIU_Interest       gi ON gi.area_id   = ppi.area_id
                                         AND gi.academic_id = @academic_id
    INNER JOIN  dbo.Partner_Professor  pp ON pp.person_id = ppi.partner_prof_id
    INNER JOIN  dbo.Person             p  ON p.person_id  = pp.person_id
    INNER JOIN  dbo.Partner_Department pd ON pd.pdept_id  = pp.pdept_id
    INNER JOIN  dbo.University         u  ON u.uni_id     = pd.partner_uni_id
    GROUP BY    pp.person_id, p.full_name, pp.title, pd.name, u.name;

    RETURN;
END
GO

CREATE OR ALTER FUNCTION dbo.FindCoSupervisors (@opp_id INT)
RETURNS @result TABLE (
    rank_no            INT PRIMARY KEY,
    partner_prof_id    INT,
    partner_professor  VARCHAR(150),
    title              VARCHAR(50),
    partner_university VARCHAR(150),
    shared_areas       INT,
    topic_areas        INT,
    is_current_co_supervisor BIT
)
AS
BEGIN

    IF @opp_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Thesis_Topic WHERE opp_id = @opp_id)
        RETURN;

    DECLARE @topic_areas INT =
        (SELECT COUNT(*) FROM dbo.Thesis_Area WHERE opp_id = @opp_id);

    DECLARE @current_co INT =
        (SELECT co_supervisor_id FROM dbo.Thesis_Topic WHERE opp_id = @opp_id);

    INSERT INTO @result (rank_no, partner_prof_id, partner_professor, title,
                         partner_university, shared_areas, topic_areas,
                         is_current_co_supervisor)
    SELECT  ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC, p.full_name ASC),
            pp.person_id,
            p.full_name,
            pp.title,
            u.name,
            COUNT(*),
            @topic_areas,
            CASE WHEN pp.person_id = @current_co THEN 1 ELSE 0 END
    FROM        dbo.Thesis_Area        ta
    INNER JOIN  dbo.PP_Interest        ppi ON ppi.area_id  = ta.area_id
    INNER JOIN  dbo.Partner_Professor  pp  ON pp.person_id = ppi.partner_prof_id
    INNER JOIN  dbo.Person             p   ON p.person_id  = pp.person_id
    INNER JOIN  dbo.Partner_Department pd  ON pd.pdept_id  = pp.pdept_id
    INNER JOIN  dbo.University         u   ON u.uni_id     = pd.partner_uni_id
    WHERE       ta.opp_id = @opp_id
    GROUP BY    pp.person_id, p.full_name, pp.title, u.name;

    RETURN;
END
GO

CREATE OR ALTER FUNCTION dbo.ViewTopicApplicants (@opp_id INT)
RETURNS @result TABLE (
    app_id              INT PRIMARY KEY,
    student_id          INT,
    applicant           VARCHAR(150),
    program             VARCHAR(150),
    gpa                 DECIMAL(3,2),
    language_level      VARCHAR(30),
    application_status  VARCHAR(20),
    app_date            DATE,
    skills_required     INT,
    skills_met          INT
)
AS
BEGIN
    IF @opp_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Thesis_Topic WHERE opp_id = @opp_id)
        RETURN;

    DECLARE @skills_required INT =
        (SELECT COUNT(*) FROM dbo.Opp_Skill WHERE opp_id = @opp_id);

    INSERT INTO @result (app_id, student_id, applicant, program, gpa,
                         language_level, application_status, app_date,
                         skills_required, skills_met)
    SELECT      a.app_id,
                s.person_id,
                p.full_name,
                pr.name,
                s.gpa,
                s.language_level,
                a.status,
                a.app_date,
                @skills_required,
                (SELECT COUNT(*)
                   FROM dbo.Opp_Skill os
                  WHERE os.opp_id = @opp_id
                    AND EXISTS (SELECT 1 FROM dbo.Student_Skill ss
                                 WHERE ss.student_id = s.person_id
                                   AND ss.skill_id   = os.skill_id))
    FROM        dbo.Application a
    INNER JOIN  dbo.Student     s  ON s.person_id  = a.student_id
    INNER JOIN  dbo.Person      p  ON p.person_id  = s.person_id
    INNER JOIN  dbo.Program     pr ON pr.program_id = s.program_id
    WHERE       a.opp_id = @opp_id;

    RETURN;
END
GO

CREATE OR ALTER PROCEDURE dbo.EvaluateInterview
    @interview_id INT,
    @outcome      VARCHAR(50),
    @notes        VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @interview_id IS NULL
        BEGIN
            PRINT 'EvaluateInterview failed: interview id is required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Interview WHERE interview_id = @interview_id)
        BEGIN
            PRINT 'EvaluateInterview failed: no interview with id '
                  + CAST(@interview_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF @outcome IS NULL OR LTRIM(RTRIM(@outcome)) = ''
        BEGIN
            PRINT 'EvaluateInterview failed: an outcome is required.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Interview
                    WHERE interview_id = @interview_id
                      AND [date] IS NOT NULL
                      AND [date] > CAST(GETDATE() AS DATE))
        BEGIN
            PRINT 'EvaluateInterview failed: that interview is scheduled in the future.';
            RETURN;
        END

        UPDATE dbo.Interview
           SET outcome = LTRIM(RTRIM(@outcome)),
               notes   = @notes
         WHERE interview_id = @interview_id;

        PRINT 'Interview outcome recorded.';
    END TRY
    BEGIN CATCH
        PRINT 'EvaluateInterview failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.CreateResearchProject
    @title            VARCHAR(200),
    @description      VARCHAR(1000),
    @start_date       DATE,
    @end_date         DATE,
    @res_agreement_id INT,
    @academic_id      INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @title IS NULL OR LTRIM(RTRIM(@title)) = ''
        BEGIN
            PRINT 'CreateResearchProject failed: a project title is required.';
            RETURN;
        END

        IF @academic_id IS NULL
           OR NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @academic_id)
        BEGIN
            PRINT 'CreateResearchProject failed: no GIU academic with that id.';
            RETURN;
        END

        IF @res_agreement_id IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM dbo.Research_Agreement
                            WHERE agreement_id = @res_agreement_id)
        BEGIN
            PRINT 'CreateResearchProject failed: no research agreement with id '
                  + CAST(@res_agreement_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF @start_date IS NOT NULL AND @end_date IS NOT NULL AND @end_date < @start_date
        BEGIN
            PRINT 'CreateResearchProject failed: the end date is before the start date.';
            RETURN;
        END

        DECLARE @project_id INT;

        BEGIN TRANSACTION;

            INSERT INTO dbo.Research_Project
                   (title, description, status, start_date, end_date, res_agreement_id)
            VALUES (LTRIM(RTRIM(@title)), @description, 'Ongoing',
                    @start_date, @end_date, @res_agreement_id);

            SET @project_id = CAST(SCOPE_IDENTITY() AS INT);

            INSERT INTO dbo.GIU_Participates (academic_id, project_id, role)
            VALUES (@academic_id, @project_id, 'Principal Investigator');

        COMMIT TRANSACTION;

        PRINT 'Research project created with project_id '
              + CAST(@project_id AS VARCHAR(10))
              + ', principal investigator registered.';
        SELECT @project_id AS project_id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        PRINT 'CreateResearchProject failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.AddProjectArea
    @project_id INT,
    @area_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @project_id IS NULL OR @area_id IS NULL
        BEGIN
            PRINT 'AddProjectArea failed: project id and area id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'AddProjectArea failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Area WHERE area_id = @area_id)
        BEGIN
            PRINT 'AddProjectArea failed: no research area with id '
                  + CAST(@area_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Project_Area
                   WHERE project_id = @project_id AND area_id = @area_id)
        BEGIN
            PRINT 'AddProjectArea failed: that area is already on the project.';
            RETURN;
        END

        INSERT INTO dbo.Project_Area (project_id, area_id)
        VALUES (@project_id, @area_id);

        PRINT 'Research area added to the project.';
    END TRY
    BEGIN CATCH
        PRINT 'AddProjectArea failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.AddGIUParticipant
    @academic_id INT,
    @project_id  INT,
    @role        VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @academic_id IS NULL OR @project_id IS NULL
        BEGIN
            PRINT 'AddGIUParticipant failed: academic id and project id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @academic_id)
        BEGIN
            PRINT 'AddGIUParticipant failed: no GIU academic with id '
                  + CAST(@academic_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'AddGIUParticipant failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.GIU_Participates
                   WHERE academic_id = @academic_id AND project_id = @project_id)
        BEGIN
            PRINT 'AddGIUParticipant failed: that academic is already on the project.';
            RETURN;
        END

        INSERT INTO dbo.GIU_Participates (academic_id, project_id, role)
        VALUES (@academic_id, @project_id, @role);

        PRINT 'GIU academic added to the project.';
    END TRY
    BEGIN CATCH
        PRINT 'AddGIUParticipant failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.AddProjectDeadline
    @project_id INT,
    @deadline   DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @project_id IS NULL OR @deadline IS NULL
        BEGIN
            PRINT 'AddProjectDeadline failed: project id and deadline are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'AddProjectDeadline failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Project_Deadline
                   WHERE project_id = @project_id AND deadline = @deadline)
        BEGIN
            PRINT 'AddProjectDeadline failed: that deadline is already recorded.';
            RETURN;
        END

        INSERT INTO dbo.Project_Deadline (project_id, deadline)
        VALUES (@project_id, @deadline);

        PRINT 'Project deadline added.';
    END TRY
    BEGIN CATCH
        PRINT 'AddProjectDeadline failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.RecordResearchOutput
    @project_id INT,
    @type       VARCHAR(30),
    @title      VARCHAR(200),
    @date       DATE,
    @reference  VARCHAR(200),
    @status     VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @project_id IS NULL
        BEGIN
            PRINT 'RecordResearchOutput failed: project id is required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'RecordResearchOutput failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF @title IS NULL OR LTRIM(RTRIM(@title)) = ''
        BEGIN
            PRINT 'RecordResearchOutput failed: an output title is required.';
            RETURN;
        END

        IF @type IS NOT NULL
           AND @type NOT IN ('Publication','Deliverable','Dataset','Report')
        BEGIN
            PRINT 'RecordResearchOutput failed: type must be Publication, Deliverable, Dataset or Report.';
            RETURN;
        END

        DECLARE @output_id INT;

        INSERT INTO dbo.Research_Output (type, title, [date], reference, status, project_id)
        VALUES (@type, LTRIM(RTRIM(@title)), @date, @reference, @status, @project_id);

        SET @output_id = CAST(SCOPE_IDENTITY() AS INT);

        PRINT 'Research output recorded with output_id ' + CAST(@output_id AS VARCHAR(10)) + '.';
        SELECT @output_id AS output_id;
    END TRY
    BEGIN CATCH
        PRINT 'RecordResearchOutput failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.LinkProjectToFunding
    @project_id INT,
    @fund_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @project_id IS NULL OR @fund_id IS NULL
        BEGIN
            PRINT 'LinkProjectToFunding failed: project id and fund id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'LinkProjectToFunding failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Funding_Opportunity WHERE fund_id = @fund_id)
        BEGIN
            PRINT 'LinkProjectToFunding failed: no funding opportunity with id '
                  + CAST(@fund_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Project_Targets_Fund
                   WHERE project_id = @project_id AND fund_id = @fund_id)
        BEGIN
            PRINT 'LinkProjectToFunding failed: that project is already linked to that fund.';
            RETURN;
        END

        INSERT INTO dbo.Project_Targets_Fund (project_id, fund_id)
        VALUES (@project_id, @fund_id);

        PRINT 'Project linked to funding opportunity.';
    END TRY
    BEGIN CATCH
        PRINT 'LinkProjectToFunding failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.ViewProjectOutputs (@project_id INT)
RETURNS @result TABLE (
    output_no  INT PRIMARY KEY,
    output_id  INT,
    type       VARCHAR(30),
    title      VARCHAR(200),
    [date]     DATE,
    reference  VARCHAR(200),
    status     VARCHAR(30)
)
AS
BEGIN
    IF @project_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        RETURN;

    INSERT INTO @result (output_no, output_id, type, title, [date], reference, status)
    SELECT  ROW_NUMBER() OVER (ORDER BY ro.[date] ASC, ro.output_id ASC),
            ro.output_id,
            ro.type,
            ro.title,
            ro.[date],
            ro.reference,
            ro.status
    FROM    dbo.Research_Output ro
    WHERE   ro.project_id = @project_id;

    RETURN;
END
GO

CREATE OR ALTER FUNCTION dbo.GetMyProjectDeadlines (@academic_id INT, @days_ahead INT)
RETURNS @result TABLE (
    deadline_no    INT PRIMARY KEY,
    project_id     INT,
    project        VARCHAR(200),
    project_status VARCHAR(30),
    my_role        VARCHAR(50),
    deadline       DATE,
    days_remaining INT
)
AS
BEGIN
    IF @academic_id IS NULL OR @days_ahead IS NULL OR @days_ahead < 0
        RETURN;

    IF NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @academic_id)
        RETURN;

    DECLARE @today DATE = CAST(GETDATE() AS DATE);

    INSERT INTO @result (deadline_no, project_id, project, project_status,
                         my_role, deadline, days_remaining)
    SELECT  ROW_NUMBER() OVER (ORDER BY pd.deadline ASC, rp.project_id ASC),
            rp.project_id,
            rp.title,
            rp.status,
            gp.role,
            pd.deadline,
            DATEDIFF(DAY, @today, pd.deadline)
    FROM        dbo.GIU_Participates gp
    INNER JOIN  dbo.Research_Project rp ON rp.project_id = gp.project_id
    INNER JOIN  dbo.Project_Deadline pd ON pd.project_id = rp.project_id
    WHERE       gp.academic_id = @academic_id
      AND       pd.deadline >= @today
      AND       pd.deadline <= DATEADD(DAY, @days_ahead, @today);

    RETURN;
END
GO

CREATE OR ALTER PROCEDURE dbo.DeclarePartnerInterest
    @partner_prof_id INT,
    @area_id         INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @partner_prof_id IS NULL OR @area_id IS NULL
        BEGIN
            PRINT 'DeclarePartnerInterest failed: professor id and area id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @partner_prof_id)
        BEGIN
            PRINT 'DeclarePartnerInterest failed: no partner professor with id '
                  + CAST(@partner_prof_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Area WHERE area_id = @area_id)
        BEGIN
            PRINT 'DeclarePartnerInterest failed: no research area with id '
                  + CAST(@area_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.PP_Interest
                   WHERE partner_prof_id = @partner_prof_id AND area_id = @area_id)
        BEGIN
            PRINT 'DeclarePartnerInterest failed: that research interest is already declared.';
            RETURN;
        END

        INSERT INTO dbo.PP_Interest (partner_prof_id, area_id)
        VALUES (@partner_prof_id, @area_id);

        PRINT 'Research interest declared.';
    END TRY
    BEGIN CATCH
        PRINT 'DeclarePartnerInterest failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.FindGIUCollaborators (@partner_prof_id INT)
RETURNS @result TABLE (
    academic_id   INT PRIMARY KEY,
    giu_academic  VARCHAR(150),
    academic_rank VARCHAR(50),
    department    VARCHAR(150),
    faculty       VARCHAR(150),
    shared_areas  INT
)
AS
BEGIN
    IF @partner_prof_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @partner_prof_id)
        RETURN;

    INSERT INTO @result (academic_id, giu_academic, academic_rank,
                         department, faculty, shared_areas)
    SELECT      ga.person_id,
                p.full_name,
                ga.academic_rank,
                d.name,
                f.name,
                COUNT(*)
    FROM        dbo.GIU_Interest  gi
    INNER JOIN  dbo.PP_Interest   ppi ON ppi.area_id = gi.area_id
                                     AND ppi.partner_prof_id = @partner_prof_id
    INNER JOIN  dbo.GIU_Academic  ga  ON ga.person_id = gi.academic_id
    INNER JOIN  dbo.Person        p   ON p.person_id  = ga.person_id
    INNER JOIN  dbo.Department    d   ON d.dept_id    = ga.dept_id
    INNER JOIN  dbo.Faculty       f   ON f.faculty_id = d.faculty_id
    GROUP BY    ga.person_id, p.full_name, ga.academic_rank, d.name, f.name;

    RETURN;
END
GO

CREATE OR ALTER PROCEDURE dbo.AcceptCoSupervision
    @opp_id           INT,
    @co_supervisor_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @opp_id IS NULL OR @co_supervisor_id IS NULL
        BEGIN
            PRINT 'AcceptCoSupervision failed: topic id and co-supervisor id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Thesis_Topic WHERE opp_id = @opp_id)
        BEGIN
            PRINT 'AcceptCoSupervision failed: no thesis topic with opp_id '
                  + CAST(@opp_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @co_supervisor_id)
        BEGIN
            PRINT 'AcceptCoSupervision failed: no partner professor with id '
                  + CAST(@co_supervisor_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        DECLARE @current INT =
            (SELECT co_supervisor_id FROM dbo.Thesis_Topic WHERE opp_id = @opp_id);

        IF @current = @co_supervisor_id
        BEGIN
            PRINT 'AcceptCoSupervision failed: that professor already co-supervises this topic.';
            RETURN;
        END

        IF @current IS NOT NULL
        BEGIN
            PRINT 'AcceptCoSupervision failed: this topic already has a co-supervisor.';
            RETURN;
        END

        UPDATE dbo.Thesis_Topic
           SET co_supervisor_id = @co_supervisor_id
         WHERE opp_id = @opp_id;

        PRINT 'Co-supervision accepted.';
    END TRY
    BEGIN CATCH
        PRINT 'AcceptCoSupervision failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.ViewCoSupervisedTopics (@co_supervisor_id INT)
RETURNS @result TABLE (
    opp_id            INT PRIMARY KEY,
    topic             VARCHAR(200),
    status            VARCHAR(30),
    giu_supervisor    VARCHAR(150),
    accepted_students VARCHAR(2000),
    accepted_count    INT
)
AS
BEGIN
    IF @co_supervisor_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @co_supervisor_id)
        RETURN;

    INSERT INTO @result (opp_id, topic, status, giu_supervisor,
                         accepted_students, accepted_count)
    SELECT      o.opp_id,
                o.title,
                o.status,
                sup.full_name,
                (SELECT STRING_AGG(sp.full_name, ', ')
                   FROM dbo.Application a
                   INNER JOIN dbo.Person sp ON sp.person_id = a.student_id
                  WHERE a.opp_id = o.opp_id AND a.status = 'Accepted'),
                (SELECT COUNT(*) FROM dbo.Application a
                  WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')
    FROM        dbo.Thesis_Topic t
    INNER JOIN  dbo.Opportunity  o   ON o.opp_id     = t.opp_id
    INNER JOIN  dbo.Person       sup ON sup.person_id = t.supervisor_id
    WHERE       t.co_supervisor_id = @co_supervisor_id;

    RETURN;
END
GO

CREATE OR ALTER PROCEDURE dbo.JoinResearchProject
    @partner_prof_id INT,
    @project_id      INT,
    @role            VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @partner_prof_id IS NULL OR @project_id IS NULL
        BEGIN
            PRINT 'JoinResearchProject failed: professor id and project id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @partner_prof_id)
        BEGIN
            PRINT 'JoinResearchProject failed: no partner professor with id '
                  + CAST(@partner_prof_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Project WHERE project_id = @project_id)
        BEGIN
            PRINT 'JoinResearchProject failed: no research project with id '
                  + CAST(@project_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.PP_Participates
                   WHERE partner_prof_id = @partner_prof_id AND project_id = @project_id)
        BEGIN
            PRINT 'JoinResearchProject failed: you are already on that project.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Research_Project
                    WHERE project_id = @project_id AND status <> 'Ongoing')
        BEGIN
            PRINT 'JoinResearchProject failed: that project is not ongoing.';
            RETURN;
        END

        INSERT INTO dbo.PP_Participates (partner_prof_id, project_id, role)
        VALUES (@partner_prof_id, @project_id, @role);

        PRINT 'Joined the research project.';
    END TRY
    BEGIN CATCH
        PRINT 'JoinResearchProject failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.ViewMyResearchProjects (@partner_prof_id INT)
RETURNS @result TABLE (
    project_id     INT PRIMARY KEY,
    project        VARCHAR(200),
    my_role        VARCHAR(50),
    status         VARCHAR(30),
    start_date     DATE,
    end_date       DATE,
    research_areas VARCHAR(2000),
    outputs        INT
)
AS
BEGIN
    IF @partner_prof_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @partner_prof_id)
        RETURN;

    INSERT INTO @result (project_id, project, my_role, status,
                         start_date, end_date, research_areas, outputs)
    SELECT      rp.project_id,
                rp.title,
                pp.role,
                rp.status,
                rp.start_date,
                rp.end_date,
                (SELECT STRING_AGG(ra.name, ', ')
                   FROM dbo.Project_Area pa
                   INNER JOIN dbo.Research_Area ra ON ra.area_id = pa.area_id
                  WHERE pa.project_id = rp.project_id),
                (SELECT COUNT(*) FROM dbo.Research_Output ro
                  WHERE ro.project_id = rp.project_id)
    FROM        dbo.PP_Participates  pp
    INNER JOIN  dbo.Research_Project rp ON rp.project_id = pp.project_id
    WHERE       pp.partner_prof_id = @partner_prof_id;

    RETURN;
END
GO

CREATE OR ALTER PROCEDURE dbo.SubmitThesisTopic
    @provider_id         INT,
    @title               VARCHAR(200),
    @description         VARCHAR(1000),
    @app_open_date       DATE,
    @app_close_date      DATE,
    @capacity            INT,
    @location_mode       VARCHAR(30),
    @agreement_id        INT,
    @expected_outcomes   VARCHAR(500),
    @funding_info        VARCHAR(300),
    @travel_info         VARCHAR(300),
    @accommodation_info  VARCHAR(300),
    @supervisor_id       INT,
    @co_supervisor_id    INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @title IS NULL OR LTRIM(RTRIM(@title)) = ''
        BEGIN
            PRINT 'SubmitThesisTopic failed: a topic title is required.';
            RETURN;
        END

        IF @provider_id IS NULL
           OR NOT EXISTS (SELECT 1 FROM dbo.Topic_Provider WHERE person_id = @provider_id)
        BEGIN
            PRINT 'SubmitThesisTopic failed: that person is not a registered topic provider.';
            RETURN;
        END

        IF @supervisor_id IS NULL
           OR NOT EXISTS (SELECT 1 FROM dbo.GIU_Academic WHERE person_id = @supervisor_id)
        BEGIN
            PRINT 'SubmitThesisTopic failed: the supervisor must be a GIU academic.';
            RETURN;
        END

        IF @co_supervisor_id IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM dbo.Partner_Professor WHERE person_id = @co_supervisor_id)
        BEGIN
            PRINT 'SubmitThesisTopic failed: the co-supervisor must be a partner professor.';
            RETURN;
        END

        IF @agreement_id IS NOT NULL
           AND NOT EXISTS (SELECT 1 FROM dbo.Cooperation_Agreement WHERE agreement_id = @agreement_id)
        BEGIN
            PRINT 'SubmitThesisTopic failed: no cooperation agreement with id '
                  + CAST(@agreement_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF @capacity IS NOT NULL AND @capacity <= 0
        BEGIN
            PRINT 'SubmitThesisTopic failed: capacity must be greater than zero.';
            RETURN;
        END

        IF @app_open_date IS NOT NULL AND @app_close_date IS NOT NULL
           AND @app_close_date < @app_open_date
        BEGIN
            PRINT 'SubmitThesisTopic failed: the closing date is before the opening date.';
            RETURN;
        END

        DECLARE @opp_id INT;

        BEGIN TRANSACTION;

            INSERT INTO dbo.Opportunity
                   (title, description, type, status, app_open_date, app_close_date,
                    capacity, location_mode, agreement_id, offered_by_rep_id)
            VALUES (LTRIM(RTRIM(@title)), @description, 'Thesis Topic', 'Open',
                    @app_open_date, @app_close_date, @capacity, @location_mode,
                    @agreement_id, NULL);

            SET @opp_id = CAST(SCOPE_IDENTITY() AS INT);

            INSERT INTO dbo.Thesis_Topic
                   (opp_id, expected_outcomes, funding_info, travel_info,
                    accommodation_info, provider_id, supervisor_id, co_supervisor_id)
            VALUES (@opp_id, @expected_outcomes, @funding_info, @travel_info,
                    @accommodation_info, @provider_id, @supervisor_id, @co_supervisor_id);

        COMMIT TRANSACTION;

        PRINT 'Thesis topic submitted with opp_id ' + CAST(@opp_id AS VARCHAR(10)) + '.';
        SELECT @opp_id AS opp_id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        PRINT 'SubmitThesisTopic failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.AddThesisArea
    @opp_id  INT,
    @area_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @opp_id IS NULL OR @area_id IS NULL
        BEGIN
            PRINT 'AddThesisArea failed: topic id and area id are both required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Thesis_Topic WHERE opp_id = @opp_id)
        BEGIN
            PRINT 'AddThesisArea failed: no thesis topic with opp_id '
                  + CAST(@opp_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Research_Area WHERE area_id = @area_id)
        BEGIN
            PRINT 'AddThesisArea failed: no research area with id '
                  + CAST(@area_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.Thesis_Area
                   WHERE opp_id = @opp_id AND area_id = @area_id)
        BEGIN
            PRINT 'AddThesisArea failed: that area is already on the topic.';
            RETURN;
        END

        INSERT INTO dbo.Thesis_Area (opp_id, area_id)
        VALUES (@opp_id, @area_id);

        PRINT 'Research area added to the thesis topic.';
    END TRY
    BEGIN CATCH
        PRINT 'AddThesisArea failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.UpdateThesisTopic
    @opp_id         INT,
    @description    VARCHAR(1000),
    @capacity       INT,
    @app_close_date DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @opp_id IS NULL
        BEGIN
            PRINT 'UpdateThesisTopic failed: topic id is required.';
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Thesis_Topic WHERE opp_id = @opp_id)
        BEGIN
            PRINT 'UpdateThesisTopic failed: no thesis topic with opp_id '
                  + CAST(@opp_id AS VARCHAR(10)) + '.';
            RETURN;
        END

        IF @description IS NULL AND @capacity IS NULL AND @app_close_date IS NULL
        BEGIN
            PRINT 'UpdateThesisTopic failed: nothing to update - all three fields are NULL.';
            RETURN;
        END

        IF @capacity IS NOT NULL AND @capacity <= 0
        BEGIN
            PRINT 'UpdateThesisTopic failed: capacity must be greater than zero.';
            RETURN;
        END

        DECLARE @accepted INT =
            (SELECT COUNT(*) FROM dbo.Application
              WHERE opp_id = @opp_id AND status = 'Accepted');

        IF @capacity IS NOT NULL AND @capacity < @accepted
        BEGIN
            PRINT 'UpdateThesisTopic failed: capacity cannot be lower than the '
                  + CAST(@accepted AS VARCHAR(10)) + ' student(s) already accepted.';
            RETURN;
        END

        IF @app_close_date IS NOT NULL
           AND EXISTS (SELECT 1 FROM dbo.Opportunity
                        WHERE opp_id = @opp_id
                          AND app_open_date IS NOT NULL
                          AND @app_close_date < app_open_date)
        BEGIN
            PRINT 'UpdateThesisTopic failed: the closing date is before the opening date.';
            RETURN;
        END

        UPDATE dbo.Opportunity
           SET description    = COALESCE(@description,    description),
               capacity       = COALESCE(@capacity,       capacity),
               app_close_date = COALESCE(@app_close_date, app_close_date)
         WHERE opp_id = @opp_id;

        PRINT 'Thesis topic updated.';
    END TRY
    BEGIN CATCH
        PRINT 'UpdateThesisTopic failed: ' + ERROR_MESSAGE();
    END CATCH
END
GO

CREATE OR ALTER FUNCTION dbo.ViewMySubmittedTopics (@provider_id INT)
RETURNS @result TABLE (
    opp_id            INT PRIMARY KEY,
    topic             VARCHAR(200),
    status            VARCHAR(30),
    capacity          INT,
    app_close_date    DATE,
    supervisor        VARCHAR(150),
    co_supervisor     VARCHAR(150),
    applications      INT,
    accepted_students INT
)
AS
BEGIN
    IF @provider_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM dbo.Topic_Provider WHERE person_id = @provider_id)
        RETURN;

    INSERT INTO @result (opp_id, topic, status, capacity, app_close_date,
                         supervisor, co_supervisor, applications, accepted_students)
    SELECT      o.opp_id,
                o.title,
                o.status,
                o.capacity,
                o.app_close_date,
                sup.full_name,
                co.full_name,
                (SELECT COUNT(*) FROM dbo.Application a
                  WHERE a.opp_id = o.opp_id),
                (SELECT COUNT(*) FROM dbo.Application a
                  WHERE a.opp_id = o.opp_id AND a.status = 'Accepted')
    FROM        dbo.Thesis_Topic t
    INNER JOIN  dbo.Opportunity  o   ON o.opp_id      = t.opp_id
    INNER JOIN  dbo.Person       sup ON sup.person_id = t.supervisor_id
    LEFT JOIN   dbo.Person       co  ON co.person_id  = t.co_supervisor_id
    WHERE       t.provider_id = @provider_id;

    RETURN;
END
GO

CREATE OR ALTER FUNCTION dbo.ViewTopicsWithoutCoSupervisor ()
RETURNS TABLE
AS
RETURN
(
    SELECT      o.opp_id,
                o.title        AS topic,
                o.status,
                o.capacity,
                o.app_close_date,
                prov.full_name AS provider,
                sup.full_name  AS supervisor,
                (SELECT STRING_AGG(ra.name, ', ')
                   FROM dbo.Thesis_Area ta
                   INNER JOIN dbo.Research_Area ra ON ra.area_id = ta.area_id
                  WHERE ta.opp_id = o.opp_id) AS research_areas
    FROM        dbo.Thesis_Topic t
    INNER JOIN  dbo.Opportunity  o    ON o.opp_id       = t.opp_id
    INNER JOIN  dbo.Person       prov ON prov.person_id = t.provider_id
    INNER JOIN  dbo.Person       sup  ON sup.person_id  = t.supervisor_id
    WHERE       t.co_supervisor_id IS NULL
);
GO

GO

CREATE OR ALTER FUNCTION dbo.GetRemainingCapacity (@opp_id INT)
RETURNS INT
AS
BEGIN
    DECLARE @capacity INT;
    DECLARE @accepted INT;

    SELECT @capacity = capacity
    FROM dbo.Opportunity
    WHERE opp_id = @opp_id;

    IF @capacity IS NULL
        RETURN 0;

    SELECT @accepted = COUNT(*)
    FROM dbo.Application
    WHERE opp_id = @opp_id
      AND status = 'Accepted';

    RETURN CASE
        WHEN (@capacity - @accepted) < 0 THEN 0
        ELSE (@capacity - @accepted)
    END;
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewOpportunityApplications (@opp_id INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        a.app_id,
        p.full_name AS student_name,
        pr.name AS program_name,
        s.gpa,
        a.app_date,
        a.status,
        COUNT(ad.file_ref) AS uploaded_documents_count
    FROM dbo.Application a
    INNER JOIN dbo.Student s ON a.student_id = s.person_id
    INNER JOIN dbo.Person p ON s.person_id = p.person_id
    LEFT JOIN dbo.Program pr ON s.program_id = pr.program_id
    LEFT JOIN dbo.Application_Document ad ON a.app_id = ad.app_id
    WHERE a.opp_id = @opp_id
    GROUP BY
        a.app_id,
        p.full_name,
        pr.name,
        s.gpa,
        a.app_date,
        a.status
);
GO

CREATE OR ALTER FUNCTION dbo.GetTransferredCredits (@part_id INT)
RETURNS DECIMAL(5,1)
AS
BEGIN
    DECLARE @total DECIMAL(5,1);

    SELECT @total = ISNULL(SUM(transferred_credits), 0.0)
    FROM dbo.Course_Equivalency
    WHERE part_id = @part_id
      AND approval_status = 'Approved';

    RETURN ISNULL(@total, 0.0);
END;
GO

CREATE OR ALTER FUNCTION dbo.GetOpportunityFillRates ()
RETURNS TABLE
AS
RETURN (
    SELECT
        o.opp_id,
        o.title AS opportunity_title,
        o.type AS opportunity_type,
        o.capacity,
        COUNT(a.app_id) AS accepted_applications,
        CAST(
            CASE
                WHEN ISNULL(o.capacity, 0) > 0
                    THEN (COUNT(a.app_id) * 100.0) / o.capacity
                ELSE 0.0
            END AS DECIMAL(5,2)
        ) AS fill_percentage
    FROM dbo.Opportunity o
    LEFT JOIN dbo.Application a
        ON o.opp_id = a.opp_id
       AND a.status = 'Accepted'
    WHERE o.status = 'Open'
    GROUP BY
        o.opp_id,
        o.title,
        o.type,
        o.capacity
);
GO

CREATE OR ALTER FUNCTION dbo.GetApplicationStatsByType ()
RETURNS TABLE
AS
RETURN (
    SELECT
        o.type AS opportunity_type,
        SUM(CASE WHEN a.status = 'Pending' THEN 1 ELSE 0 END) AS pending_count,
        SUM(CASE WHEN a.status = 'Accepted' THEN 1 ELSE 0 END) AS accepted_count,
        SUM(CASE WHEN a.status = 'Rejected' THEN 1 ELSE 0 END) AS rejected_count
    FROM dbo.Opportunity o
    LEFT JOIN dbo.Application a ON o.opp_id = a.opp_id
    GROUP BY o.type
);
GO

CREATE OR ALTER PROCEDURE dbo.CreateShortProgram
    @title VARCHAR(200),
    @description VARCHAR(1000),
    @app_open_date DATE,
    @app_close_date DATE,
    @capacity INT,
    @location_mode VARCHAR(30),
    @agreement_id INT,
    @duration VARCHAR(50),
    @location VARCHAR(100),
    @hosting_arrangements VARCHAR(300),
    @host_uni_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @title IS NULL OR LTRIM(RTRIM(@title)) = ''
            THROW 50001, 'Title cannot be empty.', 1;

        IF @app_open_date > @app_close_date
            THROW 50002, 'Application open date cannot be after close date.', 1;

        IF @capacity IS NULL OR @capacity <= 0
            THROW 50003, 'Capacity must be greater than zero.', 1;

        IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Cooperation_Agreement WHERE agreement_id = @agreement_id)
            THROW 50004, 'Referenced cooperation agreement does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.University WHERE uni_id = @host_uni_id)
            THROW 50005, 'Host university does not exist.', 1;

        BEGIN TRANSACTION;

        INSERT INTO dbo.Opportunity (
            title, description, type, status, app_open_date, app_close_date,
            capacity, location_mode, agreement_id, offered_by_rep_id
        )
        VALUES (
            @title, @description, 'Short Program', 'Open', @app_open_date, @app_close_date,
            @capacity, @location_mode, @agreement_id, NULL
        );

        DECLARE @opp_id INT = SCOPE_IDENTITY();

        INSERT INTO dbo.Short_Program (
            opp_id, duration, location, hosting_arrangements, host_uni_id
        )
        VALUES (
            @opp_id, @duration, @location, @hosting_arrangements, @host_uni_id
        );

        COMMIT TRANSACTION;

        SELECT @opp_id AS opp_id, 'Short program created successfully.' AS message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateMobilityProgram
    @title VARCHAR(200),
    @description VARCHAR(1000),
    @app_open_date DATE,
    @app_close_date DATE,
    @capacity INT,
    @location_mode VARCHAR(30),
    @agreement_id INT,
    @mobility_type VARCHAR(50),
    @duration VARCHAR(50),
    @sending_uni_id INT,
    @host_uni_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @title IS NULL OR LTRIM(RTRIM(@title)) = ''
            THROW 50001, 'Title cannot be empty.', 1;

        IF @app_open_date > @app_close_date
            THROW 50002, 'Application open date cannot be after close date.', 1;

        IF @capacity IS NULL OR @capacity <= 0
            THROW 50003, 'Capacity must be greater than zero.', 1;

        IF @agreement_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Cooperation_Agreement WHERE agreement_id = @agreement_id)
            THROW 50004, 'Referenced cooperation agreement does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.University WHERE uni_id = @sending_uni_id)
            THROW 50005, 'Sending university does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.University WHERE uni_id = @host_uni_id)
            THROW 50006, 'Host university does not exist.', 1;

        BEGIN TRANSACTION;

        INSERT INTO dbo.Opportunity (
            title, description, type, status, app_open_date, app_close_date,
            capacity, location_mode, agreement_id, offered_by_rep_id
        )
        VALUES (
            @title, @description, 'Mobility Program', 'Open', @app_open_date, @app_close_date,
            @capacity, @location_mode, @agreement_id, NULL
        );

        DECLARE @opp_id INT = SCOPE_IDENTITY();

        INSERT INTO dbo.Mobility_Program (
            opp_id, mobility_type, duration, sending_uni_id, host_uni_id
        )
        VALUES (
            @opp_id, @mobility_type, @duration, @sending_uni_id, @host_uni_id
        );

        COMMIT TRANSACTION;

        SELECT @opp_id AS opp_id, 'Mobility program created successfully.' AS message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddOpportunityField
    @opp_id INT,
    @field_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Field WHERE field_id = @field_id)
            THROW 50002, 'Academic field does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Field WHERE opp_id = @opp_id AND field_id = @field_id)
            THROW 50003, 'Field is already assigned to this opportunity.', 1;

        INSERT INTO dbo.Opp_Field (opp_id, field_id)
        VALUES (@opp_id, @field_id);

        SELECT 'Field added to opportunity successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddEligibleProgram
    @opp_id INT,
    @program_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Program WHERE program_id = @program_id)
            THROW 50002, 'Program does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Eligible_Program WHERE opp_id = @opp_id AND program_id = @program_id)
            THROW 50003, 'Program is already marked eligible for this opportunity.', 1;

        INSERT INTO dbo.Opp_Eligible_Program (opp_id, program_id)
        VALUES (@opp_id, @program_id);

        SELECT 'Eligible program added to opportunity successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddOpportunityPrerequisite
    @opp_id INT,
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id = @course_id)
            THROW 50002, 'Course does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Prereq_Course WHERE opp_id = @opp_id AND course_id = @course_id)
            THROW 50003, 'Course is already a prerequisite for this opportunity.', 1;

        INSERT INTO dbo.Opp_Prereq_Course (opp_id, course_id)
        VALUES (@opp_id, @course_id);

        SELECT 'Prerequisite course added to opportunity successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddRequiredSkill
    @opp_id INT,
    @skill_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Skill WHERE skill_id = @skill_id)
            THROW 50002, 'Skill does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Skill WHERE opp_id = @opp_id AND skill_id = @skill_id)
            THROW 50003, 'Skill is already required for this opportunity.', 1;

        INSERT INTO dbo.Opp_Skill (opp_id, skill_id)
        VALUES (@opp_id, @skill_id);

        SELECT 'Required skill added to opportunity successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddLanguageRequirement
    @opp_id INT,
    @language_req VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF @language_req IS NULL OR LTRIM(RTRIM(@language_req)) = ''
            THROW 50002, 'Language requirement cannot be empty.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Language_Req WHERE opp_id = @opp_id AND language_req = @language_req)
            THROW 50003, 'Language requirement already exists for this opportunity.', 1;

        INSERT INTO dbo.Opp_Language_Req (opp_id, language_req)
        VALUES (@opp_id, @language_req);

        SELECT 'Language requirement added successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddRelevantDate
    @opp_id INT,
    @relevant_date DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF @relevant_date IS NULL
            THROW 50002, 'Relevant date cannot be null.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Opp_Relevant_Date WHERE opp_id = @opp_id AND relevant_date = @relevant_date)
            THROW 50003, 'Relevant date already recorded for this opportunity.', 1;

        INSERT INTO dbo.Opp_Relevant_Date (opp_id, relevant_date)
        VALUES (@opp_id, @relevant_date);

        SELECT 'Relevant date added successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateOpportunityStatus
    @opp_id INT,
    @status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
            THROW 50001, 'Opportunity does not exist.', 1;

        IF @status NOT IN ('Open', 'Closed', 'Cancelled')
            THROW 50002, 'Invalid status. Allowed values: Open, Closed, Cancelled.', 1;

        UPDATE dbo.Opportunity
        SET status = @status
        WHERE opp_id = @opp_id;

        SELECT 'Opportunity status updated successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.ScheduleInterview
    @app_id INT,
    @date DATE,
    @time TIME,
    @location_mode VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Application WHERE app_id = @app_id)
            THROW 50001, 'Application does not exist.', 1;

        IF @date IS NULL OR @time IS NULL
            THROW 50002, 'Interview date and time are required.', 1;

        INSERT INTO dbo.Interview ([date], [time], location_mode, outcome, notes, app_id)
        VALUES (@date, @time, @location_mode, 'Scheduled', NULL, @app_id);

        DECLARE @interview_id INT = SCOPE_IDENTITY();

        SELECT @interview_id AS interview_id, 'Interview scheduled successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AssignInterviewer
    @interview_id INT,
    @interviewer_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Interview WHERE interview_id = @interview_id)
            THROW 50001, 'Interview does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Interviewer WHERE interviewer_id = @interviewer_id)
            THROW 50002, 'Interviewer does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Conducts_Interview WHERE interview_id = @interview_id AND interviewer_id = @interviewer_id)
            THROW 50003, 'Interviewer is already assigned to this interview.', 1;

        INSERT INTO dbo.Conducts_Interview (interviewer_id, interview_id)
        VALUES (@interviewer_id, @interview_id);

        SELECT 'Interviewer assigned successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.DecideApplication
    @app_id INT,
    @status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @opp_id INT;
        DECLARE @student_id INT;
        DECLARE @current_status VARCHAR(30);

        SELECT
            @opp_id = opp_id,
            @student_id = student_id,
            @current_status = status
        FROM dbo.Application
        WHERE app_id = @app_id;

        IF @opp_id IS NULL
            THROW 50001, 'Application does not exist.', 1;

        IF @status NOT IN ('Accepted', 'Rejected')
            THROW 50002, 'Decision status must be Accepted or Rejected.', 1;

        IF @current_status = 'Withdrawn'
            THROW 50003, 'Cannot decide on a withdrawn application.', 1;

        IF @status = 'Accepted'
        BEGIN
            IF dbo.GetRemainingCapacity(@opp_id) <= 0
                THROW 50004, 'Cannot accept application: opportunity has no remaining capacity.', 1;

            IF dbo.HasAcceptedThesis(@student_id) = 1
                THROW 50005, 'Cannot accept application: student already holds an accepted thesis.', 1;
        END

        UPDATE dbo.Application
        SET status = @status,
            decision_date = CAST(GETDATE() AS DATE)
        WHERE app_id = @app_id;

        SELECT 'Application decision recorded successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.CreateParticipation
    @app_id INT,
    @start_date DATE,
    @end_date DATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @app_status VARCHAR(30);
        DECLARE @opp_id INT;
        DECLARE @opp_type VARCHAR(30);

        SELECT
            @app_status = a.status,
            @opp_id = a.opp_id,
            @opp_type = o.type
        FROM dbo.Application a
        INNER JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
        WHERE a.app_id = @app_id;

        IF @opp_id IS NULL
            THROW 50001, 'Application does not exist.', 1;

        IF @app_status <> 'Accepted'
            THROW 50002, 'Participation can only be created for an accepted application.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Participation WHERE app_id = @app_id)
            THROW 50003, 'Participation record already exists for this application.', 1;

        IF @start_date > @end_date
            THROW 50004, 'Start date cannot be after end date.', 1;

        BEGIN TRANSACTION;

        INSERT INTO dbo.Participation (status, start_date, end_date, app_id)
        VALUES ('Ongoing', @start_date, @end_date, @app_id);

        DECLARE @part_id INT = SCOPE_IDENTITY();

        IF EXISTS (SELECT 1 FROM dbo.Mobility_Program WHERE opp_id = @opp_id) OR @opp_type = 'Mobility Program'
        BEGIN
            DECLARE @host_uni_id INT;
            SELECT @host_uni_id = host_uni_id
            FROM dbo.Mobility_Program
            WHERE opp_id = @opp_id;

            INSERT INTO dbo.Mobility (part_id, pre_travel_status, during_status, post_status, final_outcome, host_uni_id)
            VALUES (@part_id, 'Pending', 'Not Started', 'Not Started', NULL, @host_uni_id);
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Program_Participation (part_id, payment_status, visa_status, travel_status)
            VALUES (@part_id, 'Pending', 'Pending', 'Pending');
        END

        COMMIT TRANSACTION;

        SELECT @part_id AS part_id, 'Participation record created successfully.' AS message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateMobilityStatus
    @part_id INT,
    @pre_travel_status VARCHAR(50),
    @during_status VARCHAR(50),
    @post_status VARCHAR(50),
    @final_outcome VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Mobility WHERE part_id = @part_id)
            THROW 50001, 'Mobility participation record does not exist.', 1;

        UPDATE dbo.Mobility
        SET pre_travel_status = ISNULL(@pre_travel_status, pre_travel_status),
            during_status = ISNULL(@during_status, during_status),
            post_status = ISNULL(@post_status, post_status),
            final_outcome = ISNULL(@final_outcome, final_outcome)
        WHERE part_id = @part_id;

        SELECT 'Mobility status updated successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateProgramParticipation
    @part_id INT,
    @payment_status VARCHAR(30),
    @visa_status VARCHAR(30),
    @travel_status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Program_Participation WHERE part_id = @part_id)
            THROW 50001, 'Program participation record does not exist.', 1;

        UPDATE dbo.Program_Participation
        SET payment_status = ISNULL(@payment_status, payment_status),
            visa_status = ISNULL(@visa_status, visa_status),
            travel_status = ISNULL(@travel_status, travel_status)
        WHERE part_id = @part_id;

        SELECT 'Program participation status updated successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.RecordCourseEquivalency
    @part_id INT,
    @host_course_title VARCHAR(150),
    @host_credits DECIMAL(4,1),
    @transferred_credits DECIMAL(4,1),
    @giu_course_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Mobility WHERE part_id = @part_id)
            THROW 50001, 'Mobility participation record does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id = @giu_course_id)
            THROW 50002, 'GIU course does not exist.', 1;

        IF @host_course_title IS NULL OR LTRIM(RTRIM(@host_course_title)) = ''
            THROW 50003, 'Host course title cannot be empty.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Course_Equivalency WHERE part_id = @part_id AND host_course_title = @host_course_title)
            THROW 50004, 'Course equivalency already recorded for this host course.', 1;

        INSERT INTO dbo.Course_Equivalency (
            part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id
        )
        VALUES (
            @part_id, @host_course_title, @host_credits, @transferred_credits, 'Pending', @giu_course_id
        );

        SELECT 'Course equivalency recorded successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.DecideCourseEquivalency
    @part_id INT,
    @host_course_title VARCHAR(150),
    @approval_status VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1 FROM dbo.Course_Equivalency
            WHERE part_id = @part_id AND host_course_title = @host_course_title
        )
            THROW 50001, 'Course equivalency record does not exist.', 1;

        IF @approval_status NOT IN ('Approved', 'Rejected')
            THROW 50002, 'Approval status must be Approved or Rejected.', 1;

        UPDATE dbo.Course_Equivalency
        SET approval_status = @approval_status
        WHERE part_id = @part_id
          AND host_course_title = @host_course_title;

        SELECT 'Course equivalency decision recorded successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.LinkFundingToMobility
    @fund_id INT,
    @part_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Funding_Opportunity WHERE fund_id = @fund_id)
            THROW 50001, 'Funding opportunity does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Mobility WHERE part_id = @part_id)
            THROW 50002, 'Mobility participation record does not exist.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Fund_Supports_Mobility WHERE fund_id = @fund_id AND part_id = @part_id)
            THROW 50003, 'Funding opportunity is already linked to this mobility.', 1;

        INSERT INTO dbo.Fund_Supports_Mobility (fund_id, part_id)
        VALUES (@fund_id, @part_id);

        SELECT 'Funding linked to mobility successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.NotifyUpcomingDeadlines
    @days_ahead INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @days_ahead IS NULL OR @days_ahead < 0
            THROW 50001, 'Days ahead must be a non-negative integer.', 1;

        DECLARE @count INT = 0;
        DECLARE @student_id INT;
        DECLARE @opp_title VARCHAR(200);
        DECLARE @close_date DATE;
        DECLARE @msg VARCHAR(500);

        DECLARE deadline_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT s.person_id, o.title, o.app_close_date
        FROM dbo.Opportunity o
        CROSS JOIN dbo.Student s
        WHERE o.status = 'Open'
          AND o.app_close_date >= CAST(GETDATE() AS DATE)
          AND o.app_close_date <= DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
          AND dbo.CheckEligibility(s.person_id, o.opp_id) = 1
          AND NOT EXISTS (
              SELECT 1 FROM dbo.Application a
              WHERE a.student_id = s.person_id AND a.opp_id = o.opp_id
          );

        OPEN deadline_cursor;
        FETCH NEXT FROM deadline_cursor INTO @student_id, @opp_title, @close_date;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @msg = CONCAT('Reminder: Opportunity "', @opp_title, '" closes on ', CONVERT(VARCHAR(10), @close_date, 23), '.');
            EXEC dbo.SendNotification
                @recipient_id = @student_id,
                @message = @msg,
                @category = 'Deadline',
                @urgency = 'High';

            SET @count = @count + 1;
            FETCH NEXT FROM deadline_cursor INTO @student_id, @opp_title, @close_date;
        END

        CLOSE deadline_cursor;
        DEALLOCATE deadline_cursor;

        SELECT @count AS notifications_sent, CONCAT(@count, ' deadline reminder(s) sent.') AS message;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'deadline_cursor') >= -1
        BEGIN
            CLOSE deadline_cursor;
            DEALLOCATE deadline_cursor;
        END
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.SubmitApplication
    @student_id INT,
    @opp_id INT,
    @info VARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @opp_status VARCHAR(30);
        DECLARE @open_date DATE;
        DECLARE @close_date DATE;

        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE person_id = @student_id)
            THROW 50001, 'Student does not exist.', 1;

        SELECT
            @opp_status = status,
            @open_date = app_open_date,
            @close_date = app_close_date
        FROM dbo.Opportunity
        WHERE opp_id = @opp_id;

        IF @opp_status IS NULL
            THROW 50002, 'Opportunity does not exist.', 1;

        IF @opp_status <> 'Open'
           OR CAST(GETDATE() AS DATE) < @open_date
           OR CAST(GETDATE() AS DATE) > @close_date
            THROW 50003, 'Opportunity is not currently open for applications.', 1;

        IF EXISTS (SELECT 1 FROM dbo.Application WHERE student_id = @student_id AND opp_id = @opp_id)
            THROW 50004, 'You have already applied to this opportunity.', 1;

        IF dbo.CheckEligibility(@student_id, @opp_id) = 0
            THROW 50005, 'Student does not meet the eligibility requirements for this opportunity.', 1;

        INSERT INTO dbo.Application (app_date, status, decision_date, info, student_id, opp_id)
        VALUES (CAST(GETDATE() AS DATE), 'Pending', NULL, @info, @student_id, @opp_id);

        DECLARE @app_id INT = SCOPE_IDENTITY();

        SELECT @app_id AS app_id, 'Application submitted successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.WithdrawApplication
    @app_id INT,
    @student_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @owner_id INT;
        DECLARE @status VARCHAR(30);

        SELECT
            @owner_id = student_id,
            @status = status
        FROM dbo.Application
        WHERE app_id = @app_id;

        IF @owner_id IS NULL
            THROW 50001, 'Application does not exist.', 1;

        IF @owner_id <> @student_id
            THROW 50002, 'Unauthorized: application does not belong to this student.', 1;

        IF @status <> 'Pending'
            THROW 50003, 'Only pending applications can be withdrawn.', 1;

        UPDATE dbo.Application
        SET status = 'Withdrawn',
            decision_date = CAST(GETDATE() AS DATE)
        WHERE app_id = @app_id;

        SELECT 'Application withdrawn successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyProfile (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.person_id,
        p.full_name,
        p.email,
        p.phone,
        p.account_status,
        s.student_no,
        s.current_semester,
        s.gpa,
        s.language_level,
        s.cv,
        pr.program_id,
        pr.name AS program_name,
        d.dept_id,
        d.name AS department_name,
        f.faculty_id,
        f.name AS faculty_name
    FROM dbo.Person p
    JOIN dbo.Student s ON p.person_id = s.person_id
    LEFT JOIN dbo.Program pr ON s.program_id = pr.program_id
    LEFT JOIN dbo.Department d ON pr.dept_id = d.dept_id
    LEFT JOIN dbo.Faculty f ON d.faculty_id = f.faculty_id
    WHERE p.person_id = @person_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyFields (@person_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT DISTINCT
        fld.field_id,
        fld.name AS field_name,
        fld.description
    FROM dbo.Student s
    JOIN dbo.Program_Field pf ON s.program_id = pf.program_id
    JOIN dbo.Field fld ON pf.field_id = fld.field_id
    WHERE s.person_id = @person_id
);
GO

CREATE OR ALTER PROCEDURE dbo.UpdateStudentProfile
    @person_id INT,
    @current_semester INT,
    @language_level VARCHAR(30),
    @cv VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE person_id = @person_id)
        BEGIN
            RAISERROR('Student with person_id %d does not exist.', 16, 1, @person_id);
            RETURN;
        END

        UPDATE dbo.Student
        SET current_semester = @current_semester,
            language_level = @language_level,
            cv = @cv
        WHERE person_id = @person_id;

        SELECT CONCAT('Updated profile for student ID ', @person_id, '.') AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddInterest
    @person_id INT,
    @interest VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE person_id = @person_id)
        BEGIN
            RAISERROR('Student with person_id %d does not exist.', 16, 1, @person_id);
            RETURN;
        END

        IF @interest IS NULL OR LTRIM(RTRIM(@interest)) = ''
        BEGIN
            RAISERROR('Interest cannot be empty.', 16, 1);
            RETURN;
        END

        IF EXISTS (
            SELECT 1 FROM dbo.Student_Interest
            WHERE person_id = @person_id AND interest = @interest
        )
        BEGIN
            RAISERROR('Interest already recorded for this student.', 16, 1);
            RETURN;
        END

        INSERT INTO dbo.Student_Interest (person_id, interest)
        VALUES (@person_id, @interest);

        SELECT 'Interest added successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddCompletedCourse
    @student_id INT,
    @course_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE person_id = @student_id)
        BEGIN
            RAISERROR('Student with ID %d does not exist.', 16, 1, @student_id);
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Course WHERE course_id = @course_id)
        BEGIN
            RAISERROR('Course with ID %d does not exist.', 16, 1, @course_id);
            RETURN;
        END

        IF EXISTS (
            SELECT 1 FROM dbo.Completed_Course
            WHERE student_id = @student_id AND course_id = @course_id
        )
        BEGIN
            RAISERROR('Completed course already exists for this student.', 16, 1);
            RETURN;
        END

        INSERT INTO dbo.Completed_Course (student_id, course_id)
        VALUES (@student_id, @course_id);

        SELECT 'Completed course recorded successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.AddMySkill
    @student_id INT,
    @skill_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Student WHERE person_id = @student_id)
        BEGIN
            RAISERROR('Student with ID %d does not exist.', 16, 1, @student_id);
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Skill WHERE skill_id = @skill_id)
        BEGIN
            RAISERROR('Skill with ID %d does not exist.', 16, 1, @skill_id);
            RETURN;
        END

        IF EXISTS (
            SELECT 1 FROM dbo.Student_Skill
            WHERE student_id = @student_id AND skill_id = @skill_id
        )
        BEGIN
            RAISERROR('Skill already exists for this student.', 16, 1);
            RETURN;
        END

        INSERT INTO dbo.Student_Skill (student_id, skill_id)
        VALUES (@student_id, @skill_id);

        SELECT 'Skill added successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.CheckEligibility
(
    @student_id INT,
    @opp_id INT
)
RETURNS BIT
AS
BEGIN
    DECLARE @student_program_id INT;

    SELECT @student_program_id = program_id
    FROM dbo.Student
    WHERE person_id = @student_id;

    IF @student_program_id IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
        RETURN 0;

    IF EXISTS (SELECT 1 FROM dbo.Opp_Eligible_Program WHERE opp_id = @opp_id)
       AND NOT EXISTS (
           SELECT 1 FROM dbo.Opp_Eligible_Program
           WHERE opp_id = @opp_id AND program_id = @student_program_id
       )
        RETURN 0;

    IF EXISTS (
        SELECT 1
        FROM dbo.Opp_Prereq_Course opc
        WHERE opc.opp_id = @opp_id
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.Completed_Course cc
              WHERE cc.student_id = @student_id AND cc.course_id = opc.course_id
          )
    )
        RETURN 0;

    IF EXISTS (
        SELECT 1
        FROM dbo.Opp_Skill osk
        WHERE osk.opp_id = @opp_id
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.Student_Skill ss
              WHERE ss.student_id = @student_id AND ss.skill_id = osk.skill_id
          )
    )
        RETURN 0;

    RETURN 1;
END;
GO

CREATE OR ALTER FUNCTION dbo.HasAcceptedThesis (@student_id INT)
RETURNS BIT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM dbo.Application a
        JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
        JOIN dbo.Thesis_Topic tt ON o.opp_id = tt.opp_id
        WHERE a.student_id = @student_id
          AND a.status = 'Accepted'
    )
        RETURN 1;

    RETURN 0;
END;
GO

CREATE OR ALTER FUNCTION dbo.BrowseOpenOpportunities (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.opp_id,
        o.title,
        o.type,
        o.location_mode,
        o.app_close_date,
        o.capacity - (
            SELECT COUNT(*)
            FROM dbo.Application a
            WHERE a.opp_id = o.opp_id AND a.status = 'Accepted'
        ) AS remaining_seats
    FROM dbo.Opportunity o
    WHERE o.status = 'Open'
      AND (@type IS NULL OR o.type = @type)
);
GO

CREATE OR ALTER FUNCTION dbo.ViewOpportunityDetails (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.opp_id,
        o.title,
        o.description,
        o.type,
        o.status,
        o.app_open_date,
        o.app_close_date,
        o.capacity,
        o.location_mode,
        o.agreement_id,
        o.offered_by_rep_id,
        sp.duration AS short_duration,
        sp.location AS short_location,
        sp.hosting_arrangements,
        mp.mobility_type,
        mp.duration AS mobility_duration,
        mp.sending_uni_id,
        mp.host_uni_id,
        tt.expected_outcomes,
        tt.funding_info,
        tt.travel_info,
        tt.accommodation_info,
        tt.provider_id,
        tt.supervisor_id,
        tt.co_supervisor_id,
        (
            SELECT STRING_AGG(fld.name, ', ')
            FROM dbo.Opp_Field ofld
            JOIN dbo.Field fld ON ofld.field_id = fld.field_id
            WHERE ofld.opp_id = o.opp_id
        ) AS fields,
        (
            SELECT STRING_AGG(pr.name, ', ')
            FROM dbo.Opp_Eligible_Program oep
            JOIN dbo.Program pr ON oep.program_id = pr.program_id
            WHERE oep.opp_id = o.opp_id
        ) AS eligible_programs,
        (
            SELECT STRING_AGG(CONCAT(c.code, ' - ', c.title), ', ')
            FROM dbo.Opp_Prereq_Course opc
            JOIN dbo.Course c ON opc.course_id = c.course_id
            WHERE opc.opp_id = o.opp_id
        ) AS prerequisite_courses,
        (
            SELECT STRING_AGG(sk.name, ', ')
            FROM dbo.Opp_Skill osk
            JOIN dbo.Skill sk ON osk.skill_id = sk.skill_id
            WHERE osk.opp_id = o.opp_id
        ) AS required_skills,
        (
            SELECT STRING_AGG(olr.language_req, ', ')
            FROM dbo.Opp_Language_Req olr
            WHERE olr.opp_id = o.opp_id
        ) AS language_requirements
    FROM dbo.Opportunity o
    LEFT JOIN dbo.Short_Program sp ON o.opp_id = sp.opp_id
    LEFT JOIN dbo.Mobility_Program mp ON o.opp_id = mp.opp_id
    LEFT JOIN dbo.Thesis_Topic tt ON o.opp_id = tt.opp_id
    WHERE o.opp_id = @opp_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewEligibleOpportunities (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.opp_id,
        o.title,
        o.type,
        o.location_mode,
        o.app_open_date,
        o.app_close_date,
        o.capacity
    FROM dbo.Opportunity o
    WHERE o.status = 'Open'
      AND dbo.CheckEligibility(@student_id, o.opp_id) = 1
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMissingRequirements
(
    @student_id INT,
    @opp_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        'Course' AS requirement_type,
        CONCAT(c.code, ' - ', c.title) AS missing_requirement
    FROM dbo.Opp_Prereq_Course opc
    JOIN dbo.Course c ON opc.course_id = c.course_id
    WHERE opc.opp_id = @opp_id
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Completed_Course cc
          WHERE cc.student_id = @student_id AND cc.course_id = opc.course_id
      )

    UNION ALL

    SELECT
        'Skill' AS requirement_type,
        sk.name AS missing_requirement
    FROM dbo.Opp_Skill osk
    JOIN dbo.Skill sk ON osk.skill_id = sk.skill_id
    WHERE osk.opp_id = @opp_id
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Student_Skill ss
          WHERE ss.student_id = @student_id AND ss.skill_id = osk.skill_id
      )
);
GO

CREATE OR ALTER FUNCTION dbo.RecommendThesisTopics (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    WITH StudentFields AS (
        SELECT DISTINCT pf.field_id
        FROM dbo.Student s
        JOIN dbo.Program_Field pf ON s.program_id = pf.program_id
        WHERE s.person_id = @student_id
    ),
    StudentSkills AS (
        SELECT DISTINCT ss.skill_id
        FROM dbo.Student_Skill ss
        WHERE ss.student_id = @student_id
    )
    SELECT
        o.opp_id,
        o.title AS thesis_title,
        o.app_close_date,
        (
            SELECT COUNT(DISTINCT ofld.field_id)
            FROM dbo.Opp_Field ofld
            JOIN StudentFields sf ON ofld.field_id = sf.field_id
            WHERE ofld.opp_id = o.opp_id
        ) AS matched_fields,
        (
            SELECT COUNT(DISTINCT osk.skill_id)
            FROM dbo.Opp_Skill osk
            JOIN StudentSkills sk ON osk.skill_id = sk.skill_id
            WHERE osk.opp_id = o.opp_id
        ) AS matched_skills,
        (
            (
                SELECT COUNT(DISTINCT ofld.field_id)
                FROM dbo.Opp_Field ofld
                JOIN StudentFields sf ON ofld.field_id = sf.field_id
                WHERE ofld.opp_id = o.opp_id
            ) +
            (
                SELECT COUNT(DISTINCT osk.skill_id)
                FROM dbo.Opp_Skill osk
                JOIN StudentSkills sk ON osk.skill_id = sk.skill_id
                WHERE osk.opp_id = o.opp_id
            )
        ) AS total_match_score
    FROM dbo.Opportunity o
    JOIN dbo.Thesis_Topic tt ON o.opp_id = tt.opp_id
    WHERE o.status = 'Open'
);
GO

CREATE OR ALTER PROCEDURE dbo.UploadApplicationDocument
    @app_id INT,
    @doc_type VARCHAR(50),
    @file_ref VARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Application WHERE app_id = @app_id)
        BEGIN
            RAISERROR('Application with ID %d does not exist.', 16, 1, @app_id);
            RETURN;
        END

        IF @doc_type IS NULL OR LTRIM(RTRIM(@doc_type)) = '' OR @file_ref IS NULL OR LTRIM(RTRIM(@file_ref)) = ''
        BEGIN
            RAISERROR('Document type and file reference are required.', 16, 1);
            RETURN;
        END

        IF EXISTS (
            SELECT 1 FROM dbo.Application_Document
            WHERE app_id = @app_id AND doc_type = @doc_type
        )
        BEGIN
            UPDATE dbo.Application_Document
            SET file_ref = @file_ref,
                upload_date = CAST(GETDATE() AS DATE)
            WHERE app_id = @app_id AND doc_type = @doc_type;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Application_Document (app_id, doc_type, file_ref)
            VALUES (@app_id, @doc_type, @file_ref);
        END

        SELECT 'Application document uploaded successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyApplications (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        a.app_id,
        o.opp_id,
        o.title AS opportunity_title,
        o.type,
        a.app_date,
        a.status,
        a.decision_date,
        (
            SELECT TOP 1 CONCAT(
                CONVERT(VARCHAR(10), iv.[date], 120), ' ',
                CONVERT(VARCHAR(8), iv.[time], 108), ' (',
                ISNULL(iv.location_mode, 'TBD'), ')'
            )
            FROM dbo.Interview iv
            WHERE iv.app_id = a.app_id
            ORDER BY iv.[date] ASC, iv.[time] ASC
        ) AS next_interview
    FROM dbo.Application a
    JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyInterviews (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        iv.interview_id,
        a.app_id,
        o.opp_id,
        o.title AS opportunity_title,
        iv.[date] AS interview_date,
        iv.[time] AS interview_time,
        iv.location_mode AS mode,
        iv.outcome
    FROM dbo.Interview iv
    JOIN dbo.Application a ON iv.app_id = a.app_id
    JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyParticipations (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        pt.part_id,
        o.opp_id,
        o.title AS opportunity_title,
        CASE
            WHEN m.part_id IS NOT NULL THEN 'Mobility'
            WHEN pp.part_id IS NOT NULL THEN 'Program Participation'
            ELSE o.type
        END AS participation_type,
        pt.start_date,
        pt.end_date,
        COALESCE(
            CONCAT('Pre: ', ISNULL(m.pre_travel_status, 'N/A'), ' | During: ', ISNULL(m.during_status, 'N/A'), ' | Post: ', ISNULL(m.post_status, 'N/A')),
            CONCAT('Payment: ', ISNULL(pp.payment_status, 'N/A'), ' | Visa: ', ISNULL(pp.visa_status, 'N/A'), ' | Travel: ', ISNULL(pp.travel_status, 'N/A')),
            pt.status
        ) AS current_status
    FROM dbo.Participation pt
    JOIN dbo.Application a ON pt.app_id = a.app_id
    JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
    LEFT JOIN dbo.Mobility m ON pt.part_id = m.part_id
    LEFT JOIN dbo.Program_Participation pp ON pt.part_id = pp.part_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewMyCourseEquivalencies (@student_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        ce.part_id,
        ce.host_course_title,
        ce.host_credits,
        c.code AS giu_course_code,
        c.title AS giu_course_title,
        ce.transferred_credits,
        ce.approval_status
    FROM dbo.Course_Equivalency ce
    JOIN dbo.Participation pt ON ce.part_id = pt.part_id
    JOIN dbo.Application a ON pt.app_id = a.app_id
    LEFT JOIN dbo.Course c ON ce.giu_course_id = c.course_id
    WHERE a.student_id = @student_id
);
GO

CREATE OR ALTER FUNCTION dbo.BrowseFunding (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
    SELECT
        fund_id,
        name,
        agency,
        type,
        amount,
        deadline,
        eligibility_conditions,
        status
    FROM dbo.Funding_Opportunity
    WHERE status = 'Open'
      AND (@type IS NULL OR type = @type)
);
GO

CREATE OR ALTER PROCEDURE dbo.NotifyApplicationStatus
    @app_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @student_id INT;
        DECLARE @status VARCHAR(20);
        DECLARE @opp_title VARCHAR(200);
        DECLARE @msg VARCHAR(500);

        SELECT
            @student_id = a.student_id,
            @status = a.status,
            @opp_title = o.title
        FROM dbo.Application a
        JOIN dbo.Opportunity o ON a.opp_id = o.opp_id
        WHERE a.app_id = @app_id;

        IF @student_id IS NULL
        BEGIN
            RAISERROR('Application with ID %d does not exist.', 16, 1, @app_id);
            RETURN;
        END

        SET @msg = CONCAT('Your application for "', @opp_title, '" is now ', @status, '.');

        EXEC dbo.SendNotification
            @recipient_id = @student_id,
            @message = @msg,
            @category = 'Application',
            @urgency = 'Normal';

        SELECT CONCAT('Notification sent for application ID ', @app_id, ' (status: ', @status, ').') AS notification_message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.UpdateCompanyProfile
    @person_id INT,
    @company_name VARCHAR(150),
    @sector VARCHAR(100),
    @position VARCHAR(100),
    @location VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Company_Rep WHERE person_id = @person_id)
        BEGIN
            RAISERROR('Company representative with person_id %d does not exist.', 16, 1, @person_id);
            RETURN;
        END

        UPDATE dbo.Company_Rep
        SET company_name = @company_name,
            sector = @sector,
            position = @position,
            location = @location
        WHERE person_id = @person_id;

        SELECT 'Company profile updated successfully.' AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE dbo.OfferPlacement
    @opp_id INT,
    @offered_by_rep_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Opportunity WHERE opp_id = @opp_id)
        BEGIN
            RAISERROR('Opportunity with ID %d does not exist.', 16, 1, @opp_id);
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Company_Rep WHERE person_id = @offered_by_rep_id)
        BEGIN
            RAISERROR('Company representative with ID %d does not exist.', 16, 1, @offered_by_rep_id);
            RETURN;
        END

        UPDATE dbo.Opportunity
        SET offered_by_rep_id = @offered_by_rep_id
        WHERE opp_id = @opp_id;

        SELECT CONCAT('Opportunity ', @opp_id, ' offered as an industry placement by rep ', @offered_by_rep_id, '.') AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.ViewMyPlacements (@offered_by_rep_id INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.opp_id,
        o.title AS opportunity_title,
        o.status,
        o.capacity,
        (
            SELECT COUNT(*)
            FROM dbo.Application a
            WHERE a.opp_id = o.opp_id
        ) AS applications_count,
        (
            SELECT COUNT(*)
            FROM dbo.Application a
            WHERE a.opp_id = o.opp_id AND a.status = 'Accepted'
        ) AS accepted_students
    FROM dbo.Opportunity o
    WHERE o.offered_by_rep_id = @offered_by_rep_id
);
GO

CREATE OR ALTER FUNCTION dbo.ViewPlacementApplicants
(
    @opp_id INT,
    @offered_by_rep_id INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        a.app_id,
        p.person_id AS student_id,
        p.full_name AS applicant_name,
        pr.name AS program_name,
        s.gpa,
        (
            SELECT STRING_AGG(sk.name, ', ')
            FROM dbo.Student_Skill ss
            JOIN dbo.Skill sk ON ss.skill_id = sk.skill_id
            WHERE ss.student_id = s.person_id
        ) AS skills,
        a.status AS application_status
    FROM dbo.Opportunity o
    JOIN dbo.Application a ON o.opp_id = a.opp_id
    JOIN dbo.Student s ON a.student_id = s.person_id
    JOIN dbo.Person p ON s.person_id = p.person_id
    LEFT JOIN dbo.Program pr ON s.program_id = pr.program_id
    WHERE o.opp_id = @opp_id
      AND o.offered_by_rep_id = @offered_by_rep_id
);
GO

CREATE OR ALTER FUNCTION dbo.GetSkillMatch
(
    @student_id INT,
    @opp_id INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @total_req INT;
    DECLARE @matched INT;

    SELECT @total_req = COUNT(*)
    FROM dbo.Opp_Skill
    WHERE opp_id = @opp_id;

    IF @total_req IS NULL OR @total_req = 0
        RETURN 100.00;

    SELECT @matched = COUNT(*)
    FROM dbo.Opp_Skill osk
    JOIN dbo.Student_Skill ss
      ON osk.skill_id = ss.skill_id
     AND ss.student_id = @student_id
    WHERE osk.opp_id = @opp_id;

    RETURN CAST((CAST(@matched AS DECIMAL(10,2)) / CAST(@total_req AS DECIMAL(10,2))) * 100.00 AS DECIMAL(5,2));
END;
GO

CREATE OR ALTER PROCEDURE dbo.ClosePlacement
    @opp_id INT,
    @offered_by_rep_id INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1 FROM dbo.Opportunity
            WHERE opp_id = @opp_id AND offered_by_rep_id = @offered_by_rep_id
        )
        BEGIN
            RAISERROR('Placement with opp_id %d for rep %d does not exist.', 16, 1, @opp_id, @offered_by_rep_id);
            RETURN;
        END

        UPDATE dbo.Opportunity
        SET status = 'Closed'
        WHERE opp_id = @opp_id
          AND offered_by_rep_id = @offered_by_rep_id;

        SELECT CONCAT('Placement ', @opp_id, ' closed to new applications.') AS message;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS error_message;
    END CATCH
END;
GO
