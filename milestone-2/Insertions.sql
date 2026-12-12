SET IDENTITY_INSERT dbo.University ON;
INSERT INTO dbo.University (uni_id, name, country, city, description) VALUES
 (1,'German International University','Egypt','Cairo','GIU, New Administrative Capital'),
 (2,'Technical University of Munich','Germany','Munich','TUM, partner university'),
 (3,'RWTH Aachen University','Germany','Aachen','RWTH, partner university'),
 (4,'University of Vienna','Austria','Vienna','Partner university in Austria'),
 (5,'Politecnico di Milano','Italy','Milan','Partner university in Italy');
SET IDENTITY_INSERT dbo.University OFF;
GO

INSERT INTO dbo.GIU (uni_id) VALUES (1);

INSERT INTO dbo.Partner_University (uni_id, partnership_status, contact_info) VALUES
 (2,'Active','International Office, io@tum.example, +49 89 1111 000'),
 (3,'Active','Global Affairs, global@rwth.example, +49 241 2222 000'),
 (4,'Active','International Relations, ir@univie.example, +43 1 3333 000'),
 (5,'Under Review','Mobility Desk, mobility@polimi.example, +39 02 4444 000');
GO

SET IDENTITY_INSERT dbo.Faculty ON;
INSERT INTO dbo.Faculty (faculty_id, name, description) VALUES
 (1,'Faculty of Informatics and Computer Science','Computing programmes at GIU'),
 (2,'Faculty of Engineering','Engineering programmes at GIU'),
 (3,'Faculty of Management','Management and business programmes at GIU');
SET IDENTITY_INSERT dbo.Faculty OFF;
GO

SET IDENTITY_INSERT dbo.Department ON;
INSERT INTO dbo.Department (dept_id, name, description, faculty_id) VALUES
 (1,'Computer Science','Core computer science department',1),
 (2,'Media Engineering','Media engineering and technology',1),
 (3,'Mechatronics','Mechatronics and robotics',2),
 (4,'Business Informatics','Business informatics and analytics',3);
SET IDENTITY_INSERT dbo.Department OFF;
GO

SET IDENTITY_INSERT dbo.Program ON;
INSERT INTO dbo.Program (program_id, name, degree_level, total_credit_hours, description, dept_id) VALUES
 (1,'BSc Informatics and Computer Science','Bachelor',180,'Undergraduate computing programme',1),
 (2,'MSc Computer Science','Master',120,'Graduate computing programme',1),
 (3,'BSc Media Engineering','Bachelor',180,'Undergraduate media engineering',2),
 (4,'BSc Mechatronics','Bachelor',180,'Undergraduate mechatronics',3),
 (5,'BSc Business Informatics','Bachelor',180,'Undergraduate business informatics',4);
SET IDENTITY_INSERT dbo.Program OFF;
GO

SET IDENTITY_INSERT dbo.Course ON;
INSERT INTO dbo.Course (course_id, code, title, credit_hours, [level], program_id) VALUES
 (1,'CSEN101','Introduction to Computer Science',6,1,1),
 (2,'CSEN201','Data Structures and Algorithms',6,2,1),
 (3,'CSEN301','Databases I',6,3,1),
 (4,'CSEN401','Software Engineering',6,4,1),
 (5,'CSEN501','Computer Networks',6,5,1),
 (6,'MATH101','Mathematics I',5,1,1),
 (7,'CSEN601','Machine Learning',6,6,2),
 (8,'MEDI201','Digital Media',5,2,3),
 (9,'MECH201','Control Systems',6,2,4),
 (10,'BINF201','Business Process Management',5,2,5);
SET IDENTITY_INSERT dbo.Course OFF;
GO

INSERT INTO dbo.Prerequisite (course_id, prereq_course_id) VALUES
 (2,1),(3,2),(4,2),(5,2),(7,2),(7,3);
GO

SET IDENTITY_INSERT dbo.Field ON;
INSERT INTO dbo.Field (field_id, name, description) VALUES
 (1,'Computer Science','Computing, software and systems'),
 (2,'Engineering','Engineering disciplines'),
 (3,'Business and Management','Business, management and economics'),
 (4,'Data Science','Data, statistics and machine learning');
SET IDENTITY_INSERT dbo.Field OFF;
GO

SET IDENTITY_INSERT dbo.Research_Area ON;
INSERT INTO dbo.Research_Area (area_id, name, description, field_id) VALUES
 (1,'Machine Learning','Supervised, unsupervised and federated learning',4),
 (2,'Computer Networks','Protocols, routing and network security',1),
 (3,'Software Engineering','Design, testing and maintenance of software',1),
 (4,'Robotics','Autonomous systems and manipulation',2),
 (5,'Human-Computer Interaction','Interaction design and usability',1),
 (6,'Data Mining','Pattern discovery in large datasets',4),
 (7,'Embedded Systems','Real-time and embedded computing',2),
 (8,'Information Security','Cryptography and secure systems',1);
SET IDENTITY_INSERT dbo.Research_Area OFF;
GO

SET IDENTITY_INSERT dbo.Skill ON;
INSERT INTO dbo.Skill (skill_id, name, category, description) VALUES
 (1,'Python','Programming','General purpose programming in Python'),
 (2,'Java','Programming','Object oriented programming in Java'),
 (3,'SQL','Databases','Relational querying and database design'),
 (4,'Machine Learning','Data','Model building and evaluation'),
 (5,'Project Management','Soft Skills','Planning and coordinating project work'),
 (6,'Data Analysis','Data','Statistical analysis and visualisation'),
 (7,'C++','Programming','Systems programming in C++'),
 (8,'Technical Writing','Soft Skills','Documentation and reporting');
SET IDENTITY_INSERT dbo.Skill OFF;
GO

INSERT INTO dbo.Program_Field (program_id, field_id) VALUES
 (1,1),(1,4),(2,1),(2,4),(3,1),(3,2),(4,2),(5,1),(5,3);
GO

SET IDENTITY_INSERT dbo.Partner_Department ON;
INSERT INTO dbo.Partner_Department (pdept_id, name, description, partner_uni_id) VALUES
 (1,'Department of Informatics','Informatics at TU Munich',2),
 (2,'Department of Mechanical Engineering','Mechanical engineering at TU Munich',2),
 (3,'Department of Computer Science','Computer science at RWTH Aachen',3),
 (4,'Faculty of Computer Science','Computer science at the University of Vienna',4),
 (5,'Department of Design and Engineering','Design and engineering at Politecnico di Milano',5);
SET IDENTITY_INSERT dbo.Partner_Department OFF;
GO

SET IDENTITY_INSERT dbo.Partner_Program ON;
INSERT INTO dbo.Partner_Program (pprog_id, name, degree_level, description, pdept_id) VALUES
 (1,'MSc Informatics','Master','Graduate informatics programme',1),
 (2,'MSc Robotics','Master','Graduate robotics programme',2),
 (3,'MSc Data Science','Master','Graduate data science programme',3),
 (4,'MSc Computer Science','Master','Graduate computer science programme',4),
 (5,'MSc Design Engineering','Master','Graduate design engineering programme',5);
SET IDENTITY_INSERT dbo.Partner_Program OFF;
GO

INSERT INTO dbo.Partner_Program_Field (pprog_id, field_id) VALUES
 (1,1),(2,2),(3,1),(3,4),(4,1),(5,2);
GO

SET IDENTITY_INSERT dbo.Person ON;
INSERT INTO dbo.Person (person_id, full_name, email, phone, account_status) VALUES
 (1,'Mariam Khaled','mariam.khaled@student.giu.example','+20 100 1000001','Active'),
 (2,'Omar Hassan','omar.hassan@student.giu.example','+20 100 1000002','Active'),
 (3,'Nour El-Din Samy','nour.samy@student.giu.example','+20 100 1000003','Active'),
 (4,'Laila Mostafa','laila.mostafa@student.giu.example','+20 100 1000004','Active'),
 (5,'Youssef Adel','youssef.adel@student.giu.example','+20 100 1000005','Inactive'),
 (6,'Salma Ibrahim','salma.ibrahim@student.giu.example','+20 100 1000006','Active'),
 (7,'Karim Fouad','karim.fouad@student.giu.example','+20 100 1000007','Active'),
 (8,'Dina Ashraf','dina.ashraf@student.giu.example','+20 100 1000008','Active'),
 (9,'Amr Shaheen','amr.shaheen@giu.example','+20 100 2000001','Active'),
 (10,'Heba Mansour','heba.mansour@giu.example','+20 100 2000002','Active'),
 (11,'Tarek Zidan','tarek.zidan@giu.example','+20 100 2000003','Active'),
 (12,'Nadia Rashed','nadia.rashed@giu.example','+20 100 2000004','Active'),
 (13,'Sherif Galal','sherif.galal@giu.example','+20 100 2000005','Active'),
 (14,'Yasmine Fouad','yasmine.fouad@giu.example','+20 100 2000006','Active'),
 (15,'Klaus Berger','k.berger@tum.example','+49 89 1111 101','Active'),
 (16,'Anja Richter','a.richter@tum.example','+49 89 1111 102','Active'),
 (17,'Markus Vogel','m.vogel@rwth.example','+49 241 2222 101','Active'),
 (18,'Elena Fischer','e.fischer@univie.example','+43 1 3333 101','Active'),
 (19,'Luca Moretti','l.moretti@polimi.example','+39 02 4444 101','Active'),
 (20,'Mona Adel','mona.adel@siemens.example','+20 100 3000001','Active'),
 (21,'Ahmed Zaki','ahmed.zaki@valeo.example','+20 100 3000002','Active'),
 (22,'Sara Hamdy','sara.hamdy@sap.example','+20 100 3000003','Active');
SET IDENTITY_INSERT dbo.Person OFF;
GO

INSERT INTO dbo.Student (person_id, student_no, current_semester, gpa, language_level, cv, program_id) VALUES
 (1,'20250001',5,1.30,'German B2','/cv/mariam_khaled.pdf',1),
 (2,'20250002',6,1.70,'German B1','/cv/omar_hassan.pdf',1),
 (3,'20250003',4,2.10,'German A2','/cv/nour_samy.pdf',1),
 (4,'20250004',7,1.10,'German C1','/cv/laila_mostafa.pdf',2),
 (5,'20250005',3,2.70,'German A2','/cv/youssef_adel.pdf',3),
 (6,'20250006',5,1.50,'German B2','/cv/salma_ibrahim.pdf',4),
 (7,'20250007',8,1.90,'German B2','/cv/karim_fouad.pdf',5),
 (8,'20250008',6,1.40,'German B1','/cv/dina_ashraf.pdf',1);
GO

INSERT INTO dbo.Student_Interest (person_id, interest) VALUES
 (1,'Artificial Intelligence'),(1,'Travelling'),
 (2,'Computer Networks'),(2,'Football'),
 (4,'Research'),(4,'Machine Learning'),
 (6,'Robotics'),(8,'Data Analysis');
GO

INSERT INTO dbo.GIU_Academic (person_id, academic_rank, dept_id) VALUES
 (9,'Professor',1),
 (10,'Associate Professor',1),
 (11,'Assistant Professor',2),
 (12,'Professor',3),
 (13,'Lecturer',4),
 (14,'Assistant Professor',1);
GO

INSERT INTO dbo.Partner_Professor (person_id, title, pdept_id) VALUES
 (15,'Professor',1),
 (16,'Senior Lecturer',2),
 (17,'Professor',3),
 (18,'Professor',4),
 (19,'Professor',5);
GO

INSERT INTO dbo.Company_Rep (person_id, company_name, sector, position, location) VALUES
 (20,'Siemens Egypt','Technology','HR Manager','Cairo'),
 (21,'Valeo Egypt','Automotive','Engineering Lead','Cairo'),
 (22,'SAP Egypt','Software','Talent Partner','Cairo');
GO

INSERT INTO dbo.Topic_Provider (person_id) VALUES (9),(10),(15),(17),(20);
GO

SET IDENTITY_INSERT dbo.Interviewer ON;
INSERT INTO dbo.Interviewer (interviewer_id, role, person_id) VALUES
 (1,'Professor',9),
 (2,'Associate Professor',10),
 (3,'Partner Professor',15),
 (4,'Company Representative',20),
 (5,'Assistant Professor',11);
SET IDENTITY_INSERT dbo.Interviewer OFF;
GO

INSERT INTO dbo.GIU_Interest (academic_id, area_id) VALUES
 (9,1),(9,3),(9,6),
 (10,1),(10,2),(10,8),
 (11,5),
 (12,4),(12,7),
 (13,6),
 (14,3),(14,5);
GO

INSERT INTO dbo.PP_Interest (partner_prof_id, area_id) VALUES
 (15,1),(15,3),(15,6),
 (16,4),(16,7),
 (17,1),(17,2),(17,6),
 (18,2),(18,8),
 (19,4);
GO

INSERT INTO dbo.Completed_Course (student_id, course_id) VALUES
 (1,1),(1,2),(1,3),(1,6),
 (2,1),(2,2),(2,3),(2,4),(2,6),
 (3,1),(3,6),
 (4,1),(4,2),(4,3),(4,4),(4,5),(4,6),
 (5,1),(5,8),
 (6,1),(6,6),(6,9),
 (7,1),(7,6),(7,10),
 (8,1),(8,2),(8,3),(8,6);
GO

INSERT INTO dbo.Student_Skill (student_id, skill_id) VALUES
 (1,1),(1,3),(1,4),
 (2,1),(2,2),(2,3),
 (3,1),
 (4,1),(4,2),(4,3),(4,4),(4,6),
 (5,8),
 (6,1),(6,7),
 (7,3),(7,5),(7,6),
 (8,1),(8,3),(8,6);
GO

SET IDENTITY_INSERT dbo.Funding_Opportunity ON;
INSERT INTO dbo.Funding_Opportunity (fund_id, name, agency, type, amount, deadline, eligibility_conditions, status) VALUES
 (1,'DAAD Short-Term Scholarship','DAAD','Scholarship',3000.00,'2027-01-15','Enrolled GIU student with a GPA better than 2.0','Open'),
 (2,'Erasmus+ Mobility Grant','European Commission','Grant',4500.00,'2026-12-31','Accepted into a mobility programme at a European partner','Open'),
 (3,'DFG Research Grant','DFG','Research Grant',150000.00,'2027-03-01','Joint project with a German partner institution','Open'),
 (4,'GIU Travel Fund','German International University','Travel Grant',1200.00,'2026-11-20','Any registered GIU student','Open'),
 (5,'Horizon Europe Call','European Commission','Research Grant',500000.00,'2026-10-01','Consortium of at least three institutions','Closed');
SET IDENTITY_INSERT dbo.Funding_Opportunity OFF;
GO

SET IDENTITY_INSERT dbo.Cooperation_Agreement ON;
INSERT INTO dbo.Cooperation_Agreement (agreement_id, title, scope, start_date, end_date, status, partner_uni_id, coordinator_id) VALUES
 (1,'GIU-TUM Student Exchange Agreement','Undergraduate and graduate student exchange in computing','2024-01-01','2027-12-31','Active',2,9),
 (2,'GIU-RWTH Joint Research Framework','Joint supervision and joint research in data science','2024-06-01','2026-12-31','Active',3,10),
 (3,'GIU-Vienna Memorandum of Understanding','General cooperation and staff exchange','2025-01-01','2026-12-20','Active',4,9),
 (4,'GIU-Milano Double Degree Agreement','Double degree pathway in engineering and design','2023-09-01','2026-11-30','Active',5,12),
 (5,'GIU-TUM Robotics Research Agreement','Collaborative robotics research','2022-01-01','2025-12-31','Expired',2,12);
SET IDENTITY_INSERT dbo.Cooperation_Agreement OFF;
GO

INSERT INTO dbo.Mobility_Agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement) VALUES
 (1,'One semester exchange, credits transferred on return',NULL,10,'Tuition waived at the host university'),
 (4,NULL,'Two semesters abroad leading to a degree from both universities',5,'Tuition paid at the home university only');
GO

INSERT INTO dbo.Mob_Agr_Semester (agreement_id, semester) VALUES
 (1,'Winter 2026'),(1,'Summer 2027'),(4,'Winter 2026');
GO

INSERT INTO dbo.Mob_Agr_Program (agreement_id, program_id) VALUES
 (1,1),(1,2),(4,1),(4,4);
GO

INSERT INTO dbo.Research_Agreement (agreement_id, ip_terms, funding_framework) VALUES
 (2,'Joint ownership of results, publication requires both parties to agree','DFG and GIU internal funding'),
 (5,'Background IP stays with the originating party','Horizon Europe');
GO

INSERT INTO dbo.Res_Agr_Area (agreement_id, area_id) VALUES
 (2,1),(2,6),(5,4),(5,7);
GO

INSERT INTO dbo.General_MoU (agreement_id, intent, collab_scope, renewal_terms) VALUES
 (3,'Declare the intention to cooperate in teaching and research',
    'Staff exchange, joint seminars and future student mobility',
    'Renewable for two further years by written agreement');
GO

SET IDENTITY_INSERT dbo.Opportunity ON;
INSERT INTO dbo.Opportunity (opp_id, title, description, type, status, app_open_date, app_close_date, capacity, location_mode, agreement_id, offered_by_rep_id) VALUES
 (1,'Exchange Semester at TU Munich','One semester of study at TU Munich with full credit transfer','Mobility Program','Open','2026-09-01','2026-12-15',5,'On-site',1,NULL),
 (2,'Double Degree with Politecnico di Milano','Two semesters in Milan leading to a degree from both universities','Mobility Program','Open','2026-10-01','2026-11-25',3,'On-site',4,NULL),
 (3,'Summer School on Machine Learning','Three week summer school hosted by RWTH Aachen','Short Program','Open','2026-09-15','2026-12-20',20,'Hybrid',2,NULL),
 (4,'Winter School on Cybersecurity','Two week winter school on applied security','Short Program','Closed','2026-06-01','2026-08-31',15,'On-site',3,NULL),
 (5,'Thesis: Federated Learning for Medical Imaging','Master thesis on privacy preserving learning across hospitals','Thesis Topic','Open','2026-10-01','2026-12-31',2,'Hybrid',2,NULL),
 (6,'Thesis: Secure Routing in IoT Networks','Bachelor or master thesis on routing security for constrained devices','Thesis Topic','Open','2026-10-01','2026-11-30',1,'On-site',2,NULL),
 (7,'Thesis: Industrial Robot Path Optimisation','Thesis on optimising robot trajectories in a production cell','Thesis Topic','Open','2026-10-15','2027-01-15',2,'On-site',NULL,NULL),
 (8,'Industrial Placement: Embedded Software at Valeo','Twelve week placement working on embedded automotive software','Short Program','Open','2026-10-01','2026-12-10',4,'On-site',NULL,21),
 (9,'Industrial Placement: Data Engineering at SAP','Ten week placement building data pipelines','Short Program','Open','2026-09-20','2026-12-31',3,'On-site',NULL,22),
 (10,'Thesis: Predictive Maintenance at Siemens','Industry supervised thesis on predictive maintenance models','Thesis Topic','Open','2026-10-01','2027-01-31',1,'Hybrid',NULL,20),
 (11,'Exchange Semester at University of Vienna','One semester in Vienna - cancelled for this intake','Mobility Program','Cancelled','2026-09-01','2026-12-01',4,'On-site',3,NULL),
 (12,'Exchange Semester at TU Munich 2025','Previous intake of the TU Munich exchange','Mobility Program','Closed','2024-09-01','2024-12-15',5,'On-site',1,NULL),
 (13,'Double Degree with Politecnico di Milano 2026','Previous intake of the Milan double degree','Mobility Program','Closed','2025-09-01','2025-12-15',3,'On-site',4,NULL);
SET IDENTITY_INSERT dbo.Opportunity OFF;
GO

INSERT INTO dbo.Mobility_Program (opp_id, mobility_type, duration, sending_uni_id, host_uni_id) VALUES
 (1,'Exchange','One semester',1,2),
 (2,'Double Degree','Two semesters',1,5),
 (11,'Exchange','One semester',1,4),
 (12,'Exchange','One semester',1,2),
 (13,'Double Degree','Two semesters',1,5);
GO

INSERT INTO dbo.Short_Program (opp_id, duration, location, hosting_arrangements, host_uni_id) VALUES
 (3,'3 weeks','Aachen','Shared student residence, breakfast included',3),
 (4,'2 weeks','Vienna','Hotel accommodation arranged by the host',4),
 (8,'12 weeks','Cairo','Accommodation arranged by the company',1),
 (9,'10 weeks','Cairo','Accommodation arranged by the company',1);
GO

INSERT INTO dbo.Thesis_Topic (opp_id, expected_outcomes, funding_info, travel_info, accommodation_info, provider_id, supervisor_id, co_supervisor_id) VALUES
 (5,'A working prototype and a conference paper','Covered by the DFG grant','Two trips to Aachen','Guest house at RWTH',10,10,17),
 (6,'A security analysis and a reference implementation','No external funding','Not required','Not required',9,9,NULL),
 (7,'An optimisation toolchain and an evaluation report','Partner funded','One trip to Munich','Arranged by the partner',15,12,15),
 (10,'A deployed model and a technical report','Funded by the company','Not required','Not required',20,9,NULL);
GO

INSERT INTO dbo.Thesis_Area (opp_id, area_id) VALUES
 (5,1),(5,6),(6,2),(6,8),(7,4),(7,7),(10,1),(10,7);
GO

INSERT INTO dbo.Opp_Field (opp_id, field_id) VALUES
 (1,1),(2,1),(3,1),(3,4),(4,1),(5,1),(5,4),(6,1),(7,2),
 (8,1),(8,2),(9,1),(9,4),(10,2),(10,4),(11,1),(12,1),(13,1);
GO

INSERT INTO dbo.Opp_Eligible_Program (opp_id, program_id) VALUES
 (1,1),(1,2),
 (2,1),(2,4),
 (3,1),(3,2),(3,3),
 (4,1),(4,2),
 (5,2),
 (6,1),(6,2),
 (7,4),
 (8,1),(8,3),
 (9,1),(9,2),(9,5),
 (10,1),(10,4),
 (11,1),(11,2),
 (12,1),(12,2),
 (13,1),(13,4);
GO

INSERT INTO dbo.Opp_Prereq_Course (opp_id, course_id) VALUES
 (1,2),(1,3),
 (2,2),
 (3,2),
 (4,3),
 (5,3),(5,7),
 (6,5),
 (7,9),
 (8,2),
 (9,3),
 (10,9),
 (11,2),
 (12,2),
 (13,2);
GO

INSERT INTO dbo.Opp_Skill (opp_id, skill_id) VALUES
 (1,1),(1,3),
 (2,2),
 (3,1),(3,4),
 (4,3),(4,8),
 (5,1),(5,4),(5,6),
 (6,1),(6,3),
 (7,7),
 (8,1),(8,7),
 (9,3),(9,6),
 (10,1),(10,6),
 (11,2),
 (12,1),
 (13,2);
GO

INSERT INTO dbo.Opp_Language_Req (opp_id, language_req) VALUES
 (1,'German B1'),(2,'German B2'),(3,'English B2'),(5,'English B2'),(8,'German A2');
GO

INSERT INTO dbo.Opp_Relevant_Date (opp_id, relevant_date) VALUES
 (1,'2027-03-01'),(1,'2027-07-31'),(2,'2027-02-15'),(3,'2027-07-05');
GO

SET IDENTITY_INSERT dbo.Application ON;
INSERT INTO dbo.Application (app_id, app_date, status, decision_date, info, student_id, opp_id) VALUES
 (1,'2026-10-05','Accepted','2026-10-20','Strong interest in distributed systems',1,1),
 (2,'2026-10-06','Pending',NULL,'Looking for a semester abroad',2,1),
 (3,'2026-10-07','Rejected','2026-10-21','Early application',3,1),
 (4,'2026-10-10','Accepted','2026-10-25','Thesis proposal attached',4,5),
 (5,'2026-10-11','Pending',NULL,'Interested in medical imaging',8,5),
 (6,'2026-10-12','Accepted','2026-10-28','Summer school application',2,3),
 (7,'2026-10-20','Pending',NULL,'Robotics background',6,7),
 (8,'2026-10-02','Accepted','2026-10-18','Data engineering experience',7,9),
 (9,'2026-10-15','Pending',NULL,'Second choice after the exchange',1,3),
 (10,'2026-10-18','Pending',NULL,'Interested in embedded work',5,8),
 (11,'2026-10-22','Pending',NULL,'Double degree application',4,2),
 (12,'2026-10-09','Withdrawn','2026-10-14','Withdrawn by the student',8,1),
 (13,'2026-10-19','Accepted','2026-11-01','Placement application',6,8),
 (14,'2026-10-25','Pending',NULL,'Industry thesis application',7,10),
 (15,'2024-10-01','Accepted','2024-10-20','Previous intake',7,12),
 (16,'2024-10-02','Accepted','2024-10-20','Previous intake',4,12),
 (17,'2025-10-01','Accepted','2025-10-20','Previous intake',2,13);
SET IDENTITY_INSERT dbo.Application OFF;
GO

INSERT INTO dbo.Application_Document (app_id, doc_type, file_ref, upload_date) VALUES
 (1,'CV','/docs/app1_cv.pdf','2026-10-05'),
 (1,'Transcript','/docs/app1_transcript.pdf','2026-10-05'),
 (1,'Motivation Letter','/docs/app1_motivation.pdf','2026-10-06'),
 (2,'CV','/docs/app2_cv.pdf','2026-10-06'),
 (3,'CV','/docs/app3_cv.pdf','2026-10-07'),
 (4,'CV','/docs/app4_cv.pdf','2026-10-10'),
 (4,'Research Proposal','/docs/app4_proposal.pdf','2026-10-10'),
 (6,'CV','/docs/app6_cv.pdf','2026-10-12'),
 (8,'CV','/docs/app8_cv.pdf','2026-10-02'),
 (8,'Transcript','/docs/app8_transcript.pdf','2026-10-02');
GO

SET IDENTITY_INSERT dbo.Interview ON;
INSERT INTO dbo.Interview (interview_id, [date], [time], location_mode, outcome, notes, app_id) VALUES
 (1,'2026-10-15','10:00','On-site','Recommended','Clear motivation and solid background',1),
 (2,'2026-11-20','11:00','Online',NULL,NULL,2),
 (3,'2026-10-16','12:00','On-site','Not Recommended','Prerequisite courses are still missing',3),
 (4,'2026-10-20','09:30','Online','Recommended','Excellent fit for the topic',4),
 (5,'2026-11-25','14:00','Online',NULL,NULL,5),
 (6,'2026-11-18','13:00','On-site',NULL,NULL,7),
 (7,'2026-10-12','15:00','Online','Recommended','Good practical experience',8);
SET IDENTITY_INSERT dbo.Interview OFF;
GO

INSERT INTO dbo.Conducts_Interview (interviewer_id, interview_id) VALUES
 (1,1),(2,1),
 (1,2),
 (2,3),
 (2,4),(3,4),
 (2,5),
 (5,6),
 (4,7);
GO

SET IDENTITY_INSERT dbo.Participation ON;
INSERT INTO dbo.Participation (part_id, status, start_date, end_date, app_id) VALUES
 (1,'Ongoing','2027-03-01','2027-07-31',1),
 (2,'Ongoing','2027-07-01','2027-07-21',6),
 (3,'Ongoing','2026-11-01','2027-01-15',8),
 (4,'Ongoing','2026-11-15','2027-02-05',13),
 (5,'Completed','2025-03-01','2025-07-31',15),
 (6,'Completed','2025-03-01','2025-07-31',16),
 (7,'Completed','2026-03-01','2026-07-31',17);
SET IDENTITY_INSERT dbo.Participation OFF;
GO

INSERT INTO dbo.Mobility (part_id, pre_travel_status, during_status, post_status, final_outcome, host_uni_id) VALUES
 (1,'Visa approved',NULL,NULL,NULL,2),
 (5,'Completed','Completed','Credits transferred','Passed with all credits recognised',2),
 (6,'Completed','Completed','Transfer in progress','Two of three courses recognised',2),
 (7,'Completed','Completed','Credits transferred','Double degree awarded',5);
GO

INSERT INTO dbo.Program_Participation (part_id, payment_status, visa_status, travel_status) VALUES
 (2,'Paid','Not required','Booked'),
 (3,'Paid','Not required','Completed'),
 (4,'Pending','Not required','Not booked');
GO

INSERT INTO dbo.Course_Equivalency (part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id) VALUES
 (5,'Advanced Algorithms',6.0,6.0,'Approved',2),
 (5,'Database Systems',5.0,5.0,'Approved',3),
 (5,'Machine Learning Basics',6.0,0.0,'Rejected',7),
 (6,'Distributed Systems',6.0,6.0,'Approved',5),
 (6,'Software Architecture',5.0,NULL,'Pending',4),
 (7,'Design Thinking',4.0,4.0,'Approved',8);
GO

INSERT INTO dbo.Fund_Supports_Mobility (fund_id, part_id) VALUES
 (1,1),(2,5),(4,6);
GO

SET IDENTITY_INSERT dbo.Professor_Visit ON;
INSERT INTO dbo.Professor_Visit (visit_id, start_date, end_date, purpose, travel_arr, accommodation_arr, status, follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id) VALUES
 (1,'2026-12-01','2026-12-07','Guest lectures and joint research meetings','Flights booked by GIU','University guest house','Planned',NULL,15,1,9,1),
 (2,'2026-11-20','2026-11-24','Joint research workshop on data mining','Flights booked by the partner','Hotel near campus','Planned',NULL,17,1,10,2),
 (3,'2026-05-10','2026-05-15','Robotics laboratory collaboration','Flights booked by GIU','University guest house','Completed','The visit produced a joint paper and a plan to exchange two doctoral students next year.',16,2,12,1),
 (4,'2027-02-10','2027-02-14','Kick-off visit under the memorandum of understanding','To be arranged','To be arranged','Requested',NULL,18,1,9,3);
SET IDENTITY_INSERT dbo.Professor_Visit OFF;
GO

INSERT INTO dbo.Agenda_Item (visit_id, seq_no, activity_type, title, date_time, location, audience) VALUES
 (1,1,'Meeting','Welcome meeting with the dean','2026-12-01 10:00','Dean office, Building A','Faculty leadership'),
 (1,2,'Lecture','Guest lecture: Federated Learning in Practice','2026-12-02 12:00','Lecture hall H1','Students and staff'),
 (1,3,'Visit','Laboratory tour','2026-12-03 09:00','CS research lab','Research group'),
 (2,1,'Workshop','Joint research workshop on data mining','2026-11-21 10:00','Seminar room S3','Research group'),
 (2,2,'Meeting','Doctoral student progress meetings','2026-11-22 13:00','Seminar room S3','Doctoral students'),
 (3,1,'Visit','Robotics laboratory visit','2026-05-11 11:00','Mechatronics lab','Research group');
GO

INSERT INTO dbo.Visit_Outcome (visit_id, outcome) VALUES
 (3,'Joint paper submitted to a robotics conference'),
 (3,'Agreement to exchange two doctoral students');
GO

SET IDENTITY_INSERT dbo.Research_Project ON;
INSERT INTO dbo.Research_Project (project_id, title, description, status, start_date, end_date, res_agreement_id) VALUES
 (1,'Federated Learning for Healthcare Data','Privacy preserving model training across several hospitals','Ongoing','2025-01-01','2027-12-31',2),
 (2,'Secure IoT Communication Protocols','Lightweight cryptographic protocols for constrained devices','Ongoing','2026-03-01','2028-02-28',2),
 (3,'Autonomous Mobile Robots in Logistics','Navigation and task allocation for warehouse robots','Completed','2022-06-01','2025-05-31',5);
SET IDENTITY_INSERT dbo.Research_Project OFF;
GO

INSERT INTO dbo.Project_Deadline (project_id, deadline) VALUES
 (1,'2026-11-30'),(1,'2027-03-31'),
 (2,'2026-12-15'),(2,'2027-06-30'),
 (3,'2025-05-31');
GO

INSERT INTO dbo.Project_Area (project_id, area_id) VALUES
 (1,1),(1,6),(2,2),(2,8),(3,4),(3,7);
GO

INSERT INTO dbo.GIU_Participates (academic_id, project_id, role) VALUES
 (10,1,'Principal Investigator'),(9,1,'Co-Investigator'),(14,1,'Researcher'),
 (9,2,'Principal Investigator'),(10,2,'Co-Investigator'),
 (12,3,'Principal Investigator');
GO

INSERT INTO dbo.PP_Participates (partner_prof_id, project_id, role) VALUES
 (17,1,'Co-Investigator'),(15,1,'Researcher'),
 (18,2,'Co-Investigator'),
 (16,3,'Co-Investigator');
GO

SET IDENTITY_INSERT dbo.Research_Output ON;
INSERT INTO dbo.Research_Output (output_id, type, title, [date], reference, status, project_id) VALUES
 (1,'Publication','Privacy Preserving Federated Learning for Medical Imaging','2026-04-15','DOI:10.1000/fl2026','Published',1),
 (2,'Dataset','Anonymised Multi-Centre Imaging Dataset','2026-07-01','ZENODO:558123','Published',1),
 (3,'Report','Year One Progress Report','2026-01-20','RPT-FL-2026-01','Submitted',1),
 (4,'Publication','Lightweight Key Exchange for Constrained IoT Devices','2026-09-10','DOI:10.1000/iot2026','Under Review',2),
 (5,'Deliverable','Final Prototype of the Logistics Robot','2025-04-30','D5.2','Published',3);
SET IDENTITY_INSERT dbo.Research_Output OFF;
GO

INSERT INTO dbo.Project_Targets_Fund (project_id, fund_id) VALUES
 (1,3),(1,5),(2,3);
GO

SET IDENTITY_INSERT dbo.Notification ON;
INSERT INTO dbo.Notification (notif_id, message, [timestamp], category, urgency, read_status, recipient_id) VALUES
 (1,'Your application to the TU Munich exchange was accepted.','2026-10-20 10:00','Application','High',1,1),
 (2,'Reminder: upload your transcript for the summer school application.','2026-10-21 09:00','Document','Normal',0,1),
 (3,'Your interview has been scheduled for 20 November 2026.','2026-11-01 08:30','Interview','High',0,2),
 (4,'Your application to the TU Munich exchange was rejected.','2026-10-21 11:00','Application','High',0,3),
 (5,'Your thesis application was accepted.','2026-10-25 12:00','Application','High',1,4),
 (6,'Your visit agenda has been published.','2026-11-05 14:00','Visit','Normal',0,15),
 (7,'A new application needs your review.','2026-11-10 09:00','Application','Normal',0,9),
 (8,'Deadline approaching: the Milan double degree closes in 12 days.','2026-11-13 08:00','Deadline','High',0,1);
SET IDENTITY_INSERT dbo.Notification OFF;
GO

GO
