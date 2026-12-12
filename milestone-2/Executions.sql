DECLARE @new_student   INT, @new_academic INT, @new_prof INT, @new_rep INT,
        @new_interviewer INT, @new_faculty INT, @new_dept INT, @new_program INT,
        @new_course INT, @new_field INT, @new_area INT, @new_skill INT,
        @new_uni INT, @new_pdept INT, @new_pprog INT, @new_notif INT;

SELECT * FROM dbo.ViewPersonInfo(1);
SELECT * FROM dbo.ViewPersonInfo(9);
SELECT * FROM dbo.ViewPersonInfo(20);

EXEC dbo.AddStudent
     @full_name = 'Hana Tarek', @email = 'hana.tarek@student.giu.example', @phone = '+20 100 1000009',
     @student_no = '20250009', @current_semester = 3, @gpa = 1.80,
     @language_level = 'German A2', @cv = '/cv/hana_tarek.pdf', @program_id = 1,
     @person_id = @new_student OUTPUT;
SELECT @new_student AS new_student_id;

EXEC dbo.AddGIUAcademic
     @full_name = 'Walid Hegazy', @email = 'walid.hegazy@giu.example', @phone = '+20 100 2000007',
     @academic_rank = 'Lecturer', @dept_id = 2, @person_id = @new_academic OUTPUT;
SELECT @new_academic AS new_academic_id;

EXEC dbo.AddPartnerProfessor
     @full_name = 'Greta Neumann', @email = 'g.neumann@tum.example', @phone = '+49 89 1111 103',
     @title = 'Professor', @pdept_id = 1, @person_id = @new_prof OUTPUT;
SELECT @new_prof AS new_partner_professor_id;

EXEC dbo.AddCompanyRep
     @full_name = 'Rania Fathy', @email = 'rania.fathy@bosch.example', @phone = '+20 100 3000004',
     @company_name = 'Bosch Egypt', @sector = 'Technology', @position = 'Recruiter',
     @location = 'Cairo', @person_id = @new_rep OUTPUT;
SELECT @new_rep AS new_company_rep_id;

EXEC dbo.UpdatePersonContact @person_id = 6, @phone = '+20 100 1999999';
SELECT person_id, email, phone FROM dbo.Person WHERE person_id = 6;

EXEC dbo.UpdateAccountStatus @person_id = @new_student, @account_status = 'Suspended';
SELECT person_id, account_status FROM dbo.Person WHERE person_id = @new_student;

EXEC dbo.RegisterTopicProvider @person_id = 11;
SELECT * FROM dbo.Topic_Provider ORDER BY person_id;

EXEC dbo.RegisterInterviewer @person_id = 12, @role = 'Professor', @interviewer_id = @new_interviewer OUTPUT;
SELECT @new_interviewer AS new_interviewer_id;

EXEC dbo.AddFaculty @name = 'Faculty of Applied Arts', @description = 'Design and applied arts programmes',
     @faculty_id = @new_faculty OUTPUT;
SELECT @new_faculty AS new_faculty_id;

EXEC dbo.AddDepartment @name = 'Graphic Design', @description = 'Visual communication and design',
     @faculty_id = @new_faculty, @dept_id = @new_dept OUTPUT;
SELECT @new_dept AS new_dept_id;

EXEC dbo.AddProgram @name = 'BSc Graphic Design', @degree_level = 'Bachelor', @total_credit_hours = 180,
     @description = 'Undergraduate graphic design', @dept_id = @new_dept, @program_id = @new_program OUTPUT;
SELECT @new_program AS new_program_id;

EXEC dbo.ClassifyProgram @program_id = @new_program, @field_id = 2;
SELECT * FROM dbo.Program_Field WHERE program_id = @new_program;

EXEC dbo.AddCourse @code = 'CSEN701', @title = 'Advanced Topics in Databases', @credit_hours = 6,
     @level = 7, @program_id = 1, @course_id = @new_course OUTPUT;
SELECT @new_course AS new_course_id;

EXEC dbo.AddPrerequisite @course_id = @new_course, @prereq_course_id = 3;
SELECT * FROM dbo.Prerequisite WHERE course_id = @new_course;

EXEC dbo.AddField @name = 'Design', @description = 'Visual and product design', @field_id = @new_field OUTPUT;
SELECT @new_field AS new_field_id;

EXEC dbo.AddResearchArea @name = 'Computer Graphics', @description = 'Rendering and visual computing',
     @field_id = 1, @area_id = @new_area OUTPUT;
SELECT @new_area AS new_area_id;

EXEC dbo.AddSkill @name = 'Cloud Computing', @category = 'Programming',
     @description = 'Deploying and operating cloud services', @skill_id = @new_skill OUTPUT;
SELECT @new_skill AS new_skill_id;

EXEC dbo.AddPartnerUniversity @name = 'ETH Zurich', @country = 'Switzerland', @city = 'Zurich',
     @description = 'Partner university in Switzerland', @partnership_status = 'Active',
     @contact_info = 'International Office, io@ethz.example', @uni_id = @new_uni OUTPUT;
SELECT @new_uni AS new_partner_university_id;

EXEC dbo.AddPartnerDepartment @name = 'Department of Computer Science', @description = 'Computer science at ETH Zurich',
     @partner_uni_id = @new_uni, @pdept_id = @new_pdept OUTPUT;
SELECT @new_pdept AS new_partner_department_id;

EXEC dbo.AddPartnerProgram @name = 'MSc Computer Science', @degree_level = 'Master',
     @description = 'Graduate computer science programme', @pdept_id = @new_pdept,
     @field_id = 1, @pprog_id = @new_pprog OUTPUT;
SELECT @new_pprog AS new_partner_program_id;
SELECT * FROM dbo.Partner_Program_Field WHERE pprog_id = @new_pprog;

SELECT * FROM dbo.GetUserStatsByRole();

EXEC dbo.SendNotification @recipient_id = 2, @message = 'Your interview has been rescheduled.',
     @category = 'Interview', @urgency = 'High', @notif_id = @new_notif OUTPUT;
SELECT * FROM dbo.Notification WHERE notif_id = @new_notif;

SELECT * FROM dbo.ViewMyNotifications(2, 0) ORDER BY [timestamp] DESC;
SELECT * FROM dbo.ViewMyNotifications(2, 1) ORDER BY [timestamp] DESC;

SELECT dbo.GetUnreadCount(1) AS unread_for_person_1;
SELECT dbo.GetUnreadCount(2) AS unread_for_person_2;

EXEC dbo.MarkNotificationRead @notif_id = 3, @recipient_id = 2;
SELECT dbo.GetUnreadCount(2) AS unread_for_person_2_after;

EXEC dbo.MarkAllNotificationsRead @recipient_id = 9;
SELECT dbo.GetUnreadCount(9) AS unread_for_person_9_after;
GO

BEGIN TRY
    EXEC dbo.AddStudent @full_name = 'Dup', @email = 'mariam.khaled@student.giu.example',
         @student_no = '29999999', @program_id = 1;
    PRINT 'NOT REJECTED: duplicate email';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.UpdateAccountStatus @person_id = 1, @account_status = 'Banned';
    PRINT 'NOT REJECTED: bad status';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.RegisterTopicProvider @person_id = 1;
    PRINT 'NOT REJECTED: student as topic provider';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.RegisterInterviewer @person_id = 1;
    PRINT 'NOT REJECTED: student as interviewer';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.AddPrerequisite @course_id = 2, @prereq_course_id = 3;
    PRINT 'NOT REJECTED: circular prerequisite';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.AddPrerequisite @course_id = 1, @prereq_course_id = 1;
    PRINT 'NOT REJECTED: self prerequisite';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.MarkNotificationRead @notif_id = 3, @recipient_id = 1;
    PRINT 'NOT REJECTED: foreign notification';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;

BEGIN TRY
    EXEC dbo.SendNotification @recipient_id = 9999, @message = 'Hello';
    PRINT 'NOT REJECTED: unknown recipient';
END TRY
BEGIN CATCH PRINT 'REJECTED: ' + ERROR_MESSAGE(); END CATCH;
GO

EXEC dbo.CreateMobilityAgreement
    'GIU-RWTH Student Exchange Agreement',
    'BSc and MSc student exchange in computer science',
    '2026-11-01',
    '2029-10-31',
    3,
    9,
    'One or two semesters exchange with credit transfer',
    NULL,
    8,
    'Tuition waived at host university'
GO

EXEC dbo.CreateResearchAgreement
    'GIU-Vienna Cybersecurity Research Framework',
    'Joint research on network and information security',
    '2026-11-01',
    '2028-10-31',
    4,
    10,
    'Shared IP rights on joint publications and patents',
    'Bilateral research grants'
GO

EXEC dbo.CreateGeneralMoU
    'GIU-Milano General Academic MoU',
    'Workshops, faculty visits, and joint curriculum development',
    '2026-11-01',
    '2028-11-01',
    5,
    12,
    'Establish long-term institutional partnership',
    'Staff mobility, joint summer schools, and seminars',
    'Automatically renewable unless terminated with 6 months notice'
GO

EXEC dbo.AddAgreementProgram 1, 3
GO

EXEC dbo.AddAgreementSemester 1, 'Winter 2027'
GO

EXEC dbo.AddAgreementResearchArea 2, 2
GO

EXEC dbo.UpdateAgreementStatus 5, 'Terminated'
GO

SELECT * FROM dbo.GetExpiringAgreements(365) ORDER BY end_date ASC
GO

SELECT * FROM dbo.ViewPartnerHistory(2)
GO

SELECT dbo.GetAgreementSeatUsage(1) AS seat_usage
GO

EXEC dbo.ScheduleProfessorVisit
    15,
    1,
    9,
    1,
    '2027-03-10',
    '2027-03-14',
    'Spring semester curriculum coordination and seminar',
    'Flights arranged by GIU',
    'GIU Guest House'
GO

EXEC dbo.AddAgendaItem
    1,
    'Seminar',
    'Joint PhD Supervision Roundtable',
    '2026-12-04 11:00',
    'Meeting Room B2',
    'Faculty members'
GO

EXEC dbo.NotifyVisitAgenda 1
GO

EXEC dbo.UpdateVisitStatus 2, 'Ongoing'
GO

EXEC dbo.CompleteProfessorVisit
    2,
    'Completed workshop with 35 participants and drafted joint DFG proposal.'
GO

EXEC dbo.AddVisitOutcome
    2,
    'Joint DFG research grant proposal drafted'
GO

SELECT * FROM dbo.ViewVisitsInPeriod('2026-11-01', '2027-03-31')
GO

SELECT * FROM dbo.GetFacultyDashboard(1)
GO

SELECT * FROM dbo.GetPartnerDashboard()
GO

SELECT * FROM dbo.GetTopPartners(3) ORDER BY accepted_students DESC
GO

SELECT * FROM dbo.RankPartnersByActivity() ORDER BY [rank] ASC
GO

SELECT * FROM dbo.GetMobilityTrend() ORDER BY [year] ASC
GO

SELECT * FROM dbo.ViewMyCoordinatedVisits(9)
GO

EXEC dbo.RequestVisit
    17,
    2,
    1,
    '2027-04-05',
    '2027-04-09',
    'Joint project review on Federated Learning'
GO

SELECT * FROM dbo.ViewVisitAgenda(1) ORDER BY seq_no ASC
GO

SELECT * FROM dbo.ViewMyUniversityPrograms(15)
GO

EXEC dbo.AddAgreementProgram 999, 3
GO

EXEC dbo.CompleteProfessorVisit 3, 'Trying to complete an already completed visit'
GO

EXEC dbo.ScheduleProfessorVisit 15, 1, 9, 2, '2027-05-01', '2027-05-05', 'Agreement belongs to another university', NULL, NULL
GO

GO

EXEC dbo.DeclareResearchInterest @academic_id = 11, @area_id = 1;
GO

EXEC dbo.RemoveResearchInterest @academic_id = 11, @area_id = 1;
GO

SELECT * FROM dbo.ViewSupervisedTopics(10);
GO

SELECT * FROM dbo.FindPartnerCollaborators(9);
GO

SELECT * FROM dbo.FindCoSupervisors(6);
GO

SELECT * FROM dbo.ViewTopicApplicants(5);
GO

EXEC dbo.EvaluateInterview
     @interview_id = 6,
     @outcome      = 'Recommended',
     @notes        = 'Strong robotics background, recommended for the topic.';
GO

EXEC dbo.CreateResearchProject
     @title            = 'Explainable Models for Clinical Decision Support',
     @description      = 'Joint project on interpretable machine learning for hospital use.',
     @start_date       = '2027-01-01',
     @end_date         = '2028-12-31',
     @res_agreement_id = 2,
     @academic_id      = 14;
GO

EXEC dbo.AddProjectArea @project_id = 4, @area_id = 1;
GO

EXEC dbo.AddGIUParticipant @academic_id = 13, @project_id = 4, @role = 'Researcher';
GO

EXEC dbo.AddProjectDeadline @project_id = 4, @deadline = '2027-06-30';
GO

EXEC dbo.RecordResearchOutput
     @project_id = 4,
     @type       = 'Report',
     @title      = 'Project Inception Report',
     @date       = '2027-02-15',
     @reference  = 'RPT-XAI-2027-01',
     @status     = 'Submitted';
GO

EXEC dbo.LinkProjectToFunding @project_id = 4, @fund_id = 3;
GO

SELECT * FROM dbo.ViewProjectOutputs(1);
GO

SELECT * FROM dbo.GetMyProjectDeadlines(10, 60);
GO

EXEC dbo.DeclarePartnerInterest @partner_prof_id = 19, @area_id = 7;
GO

SELECT * FROM dbo.FindGIUCollaborators(15);
GO

EXEC dbo.AcceptCoSupervision @opp_id = 6, @co_supervisor_id = 18;
GO

SELECT * FROM dbo.ViewCoSupervisedTopics(17);
GO

EXEC dbo.JoinResearchProject @partner_prof_id = 19, @project_id = 4, @role = 'Researcher';
GO

SELECT * FROM dbo.ViewMyResearchProjects(17);
GO

EXEC dbo.SubmitThesisTopic
     @provider_id        = 9,
     @title              = 'Thesis: Intrusion Detection for Campus Networks',
     @description        = 'Build and evaluate a detection pipeline on campus traffic.',
     @app_open_date      = '2026-12-01',
     @app_close_date     = '2027-02-01',
     @capacity           = 2,
     @location_mode      = 'On-site',
     @agreement_id       = 2,
     @expected_outcomes  = 'A working detector and an evaluation report.',
     @funding_info       = 'No external funding.',
     @travel_info        = 'Not required.',
     @accommodation_info = 'Not required.',
     @supervisor_id      = 9,
     @co_supervisor_id   = NULL;
GO

EXEC dbo.AddThesisArea @opp_id = 14, @area_id = 8;
GO

EXEC dbo.UpdateThesisTopic
     @opp_id         = 14,
     @description    = 'Build and evaluate a detection pipeline on real campus traffic.',
     @capacity       = 3,
     @app_close_date = '2027-03-01';
GO

SELECT * FROM dbo.ViewMySubmittedTopics(9);
GO

SELECT * FROM dbo.ViewTopicsWithoutCoSupervisor();
GO

GO

EXEC dbo.DeclareResearchInterest @academic_id = 9, @area_id = 1;
GO

EXEC dbo.DeclareResearchInterest @academic_id = 999, @area_id = 1;
GO

EXEC dbo.RemoveResearchInterest @academic_id = 11, @area_id = 4;
GO

EXEC dbo.EvaluateInterview @interview_id = 5, @outcome = 'Recommended', @notes = 'too early';
GO

EXEC dbo.RecordResearchOutput @project_id = 1, @type = 'Poster', @title = 'A poster',
     @date = '2026-11-01', @reference = 'P-1', @status = 'Draft';
GO

EXEC dbo.CreateResearchProject @title = 'Backwards Project', @description = NULL,
     @start_date = '2027-06-01', @end_date = '2027-01-01',
     @res_agreement_id = 2, @academic_id = 9;
GO

EXEC dbo.AcceptCoSupervision @opp_id = 5, @co_supervisor_id = 18;
GO

EXEC dbo.JoinResearchProject @partner_prof_id = 19, @project_id = 3, @role = 'Researcher';
GO

EXEC dbo.SubmitThesisTopic
     @provider_id = 1, @title = 'Thesis: Not Allowed', @description = NULL,
     @app_open_date = '2026-12-01', @app_close_date = '2027-02-01', @capacity = 1,
     @location_mode = 'On-site', @agreement_id = NULL, @expected_outcomes = NULL,
     @funding_info = NULL, @travel_info = NULL, @accommodation_info = NULL,
     @supervisor_id = 9, @co_supervisor_id = NULL;
GO

EXEC dbo.UpdateThesisTopic @opp_id = 14, @description = NULL, @capacity = 0,
     @app_close_date = NULL;
GO

SELECT * FROM dbo.ViewSupervisedTopics(999);
GO
SELECT * FROM dbo.GetMyProjectDeadlines(10, -1);
GO
SELECT * FROM dbo.FindCoSupervisors(1);
GO

GO

SELECT dbo.GetRemainingCapacity(1) AS remaining_capacity_opp1;
SELECT * FROM dbo.ViewOpportunityApplications(1);
SELECT dbo.GetTransferredCredits(5) AS transferred_credits_p5;
SELECT * FROM dbo.GetOpportunityFillRates();
SELECT * FROM dbo.GetApplicationStatsByType();

EXEC dbo.CreateShortProgram
    @title = 'Berlin Robotics Camp',
    @description = 'Two-week robotics workshop',
    @app_open_date = '2026-04-01',
    @app_close_date = '2026-06-01',
    @capacity = 15,
    @location_mode = 'On-site',
    @agreement_id = 1,
    @duration = '2 Weeks',
    @location = 'Berlin',
    @hosting_arrangements = 'Campus housing',
    @host_uni_id = 2;
EXEC dbo.CreateMobilityProgram
    @title = 'Stuttgart Exchange 2027',
    @description = 'Semester exchange at University of Stuttgart',
    @app_open_date = '2026-04-01',
    @app_close_date = '2026-07-01',
    @capacity = 5,
    @location_mode = 'On-site',
    @agreement_id = 1,
    @mobility_type = 'Exchange',
    @duration = '1 Semester',
    @sending_uni_id = 1,
    @host_uni_id = 3;
EXEC dbo.AddOpportunityField @opp_id = 1, @field_id = 2;
EXEC dbo.AddEligibleProgram @opp_id = 1, @program_id = 3;
EXEC dbo.AddOpportunityPrerequisite @opp_id = 1, @course_id = 6;
EXEC dbo.AddRequiredSkill @opp_id = 1, @skill_id = 2;
EXEC dbo.AddLanguageRequirement @opp_id = 1, @language_req = 'German A2';
EXEC dbo.AddRelevantDate @opp_id = 1, @relevant_date = '2026-06-15';
EXEC dbo.UpdateOpportunityStatus @opp_id = 3, @status = 'Open';
EXEC dbo.ScheduleInterview @app_id = 2, @date = '2026-05-10', @time = '11:00:00', @location_mode = 'Online';
EXEC dbo.AssignInterviewer @interview_id = 1, @interviewer_id = 3;
EXEC dbo.DecideApplication @app_id = 2, @status = 'Accepted';
EXEC dbo.CreateParticipation @app_id = 2, @start_date = '2027-03-01', @end_date = '2027-08-31';
EXEC dbo.UpdateMobilityStatus @part_id = 1, @pre_travel_status = 'Cleared', @during_status = 'Enrolled', @post_status = 'Pending', @final_outcome = NULL;
EXEC dbo.UpdateProgramParticipation @part_id = 2, @payment_status = 'Paid', @visa_status = 'Approved', @travel_status = 'Completed';
EXEC dbo.RecordCourseEquivalency @part_id = 1, @host_course_title = 'Advanced Databases', @host_credits = 5.0, @transferred_credits = 4.0, @giu_course_id = 2;
EXEC dbo.DecideCourseEquivalency @part_id = 1, @host_course_title = 'Advanced Databases', @approval_status = 'Approved';
EXEC dbo.LinkFundingToMobility @fund_id = 2, @part_id = 1;
EXEC dbo.NotifyUpcomingDeadlines @days_ahead = 14;
EXEC dbo.SubmitApplication @student_id = 8, @opp_id = 9, @info = 'Applying for Munich Summer AI School';
EXEC dbo.WithdrawApplication @app_id = 9, @student_id = 1;
GO

SELECT * FROM dbo.ViewMyProfile(1);
SELECT * FROM dbo.ViewMyFields(1);
SELECT dbo.CheckEligibility(4, 6) AS elig_4_6, dbo.CheckEligibility(3, 1) AS elig_3_1;
SELECT dbo.HasAcceptedThesis(4) AS thesis_4, dbo.HasAcceptedThesis(1) AS thesis_1;
SELECT * FROM dbo.BrowseOpenOpportunities('Short Program');
SELECT * FROM dbo.ViewOpportunityDetails(1);
SELECT * FROM dbo.ViewEligibleOpportunities(4);
SELECT * FROM dbo.ViewMissingRequirements(3, 1);
SELECT * FROM dbo.RecommendThesisTopics(1) ORDER BY total_match_score DESC;
SELECT * FROM dbo.ViewMyApplications(1);
SELECT * FROM dbo.ViewMyInterviews(2);
SELECT * FROM dbo.ViewMyParticipations(1);
SELECT * FROM dbo.ViewMyCourseEquivalencies(7);
SELECT * FROM dbo.BrowseFunding('Scholarship');
SELECT * FROM dbo.ViewMyPlacements(21);
SELECT * FROM dbo.ViewPlacementApplicants(9, 22);
SELECT dbo.GetSkillMatch(1, 9) AS skill_match_1_9;

EXEC dbo.UpdateStudentProfile @person_id = 1, @current_semester = 6, @language_level = 'German B2', @cv = '/cv/mariam_khaled_v2.pdf';
EXEC dbo.AddInterest @person_id = 1, @interest = 'Distributed Systems';
EXEC dbo.AddCompletedCourse @student_id = 3, @course_id = 2;
EXEC dbo.AddMySkill @student_id = 3, @skill_id = 3;
EXEC dbo.UploadApplicationDocument @app_id = 2, @doc_type = 'Transcript', @file_ref = '/docs/app2_transcript.pdf';
EXEC dbo.NotifyApplicationStatus @app_id = 1;
EXEC dbo.UpdateCompanyProfile @person_id = 20, @company_name = 'Siemens Egypt', @sector = 'Technology & Energy', @position = 'Senior HR Manager', @location = 'Cairo';
EXEC dbo.OfferPlacement @opp_id = 8, @offered_by_rep_id = 21;
EXEC dbo.ClosePlacement @opp_id = 8, @offered_by_rep_id = 21;
GO
