CREATE DATABASE IF NOT EXISTS job_application_tracker;
USE job_application_tracker;

CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Authentication
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    -- Profile
    full_name VARCHAR(255) NOT NULL,
    avatar_url VARCHAR(500) NULL,
    headline VARCHAR(255) NULL,
    summary TEXT NULL,
    skills JSON NULL,
    experience TEXT NULL,
    target_roles JSON NULL,
    years_of_experience TINYINT UNSIGNED DEFAULT 0,
    -- Status
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Constraints
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT chk_users_years_of_experience
        CHECK (years_of_experience >= 0)
);

CREATE TABLE resumes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationship
    user_id BIGINT UNSIGNED NOT NULL,
    -- Resume Information
    title VARCHAR(255) NOT NULL,
    version VARCHAR(50) NULL,
    file_name VARCHAR(255) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    file_size BIGINT UNSIGNED NOT NULL,
    -- Parsed content for AI
    parsed_content LONGTEXT NULL,
    -- Default resume
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Foreign Key
    CONSTRAINT fk_resume_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);

CREATE TABLE applications (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationships
    user_id BIGINT UNSIGNED NOT NULL,          -- fixed: was INT UNSIGNED
    resume_id BIGINT UNSIGNED NULL,
    -- Company Information
    company VARCHAR(255) NOT NULL,
    position VARCHAR(255) NOT NULL,
    job_url VARCHAR(1000) NULL,
    job_description LONGTEXT NULL,
    -- Location
    location VARCHAR(255) NULL,
    work_type ENUM(
        'REMOTE',
        'HYBRID',
        'ONSITE'
    ) DEFAULT 'ONSITE',
    employment_type ENUM(
        'FULL_TIME',
        'PART_TIME',
        'INTERNSHIP',
        'CONTRACT'
    ) DEFAULT 'FULL_TIME',
    -- Salary
    salary_min DECIMAL(10,2) NULL,
    salary_max DECIMAL(10,2) NULL,
    currency VARCHAR(10) DEFAULT 'USD',
    -- Application Information
    source VARCHAR(100) NULL,
    priority ENUM(
        'LOW',
        'MEDIUM',
        'HIGH'
    ) DEFAULT 'MEDIUM',
    status ENUM(
        'WISHLIST',
        'APPLIED',
        'PHONE_SCREEN',
        'INTERVIEW',
        'TECHNICAL_TEST',
        'OFFER',
        'REJECTED',
        'GHOSTED',
        'WITHDRAWN'
    ) DEFAULT 'WISHLIST',
    -- Recruiter
    recruiter_name VARCHAR(255) NULL,
    recruiter_email VARCHAR(255) NULL,
    recruiter_linkedin VARCHAR(500) NULL,
    -- Dates
    applied_date DATE NULL,
    interview_date DATETIME NULL,
    deadline DATE NULL,
    -- AI
    latest_match_score DECIMAL(5,2) NULL,
    -- UI
    is_favorite BOOLEAN NOT NULL DEFAULT FALSE,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Constraints
    CONSTRAINT fk_application_user
        FOREIGN KEY (user_id)
        REFERENCES users(id),
    CONSTRAINT fk_application_resume
        FOREIGN KEY (resume_id)
        REFERENCES resumes(id)
        ON DELETE SET NULL,
    CONSTRAINT chk_salary
        CHECK (
            salary_min IS NULL
            OR salary_max IS NULL
            OR salary_min <= salary_max
        )
);

CREATE TABLE application_notes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationships
    application_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    -- Note Content
    content TEXT NOT NULL,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Foreign Keys
    CONSTRAINT fk_application_note_application
        FOREIGN KEY (application_id)
        REFERENCES applications(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_application_note_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);

CREATE TABLE attachments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationship
    application_id BIGINT UNSIGNED NOT NULL,
    -- Attachment Information
    type ENUM(
        'RESUME',
        'COVER_LETTER',
        'PORTFOLIO',
        'CERTIFICATE',
        'TRANSCRIPT',
        'OTHER'
    ) NOT NULL,
    original_file_name VARCHAR(255) NOT NULL,
    stored_file_name VARCHAR(255) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    extension VARCHAR(20) NOT NULL,
    file_size BIGINT UNSIGNED NOT NULL,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Foreign Key
    CONSTRAINT fk_attachment_application
        FOREIGN KEY (application_id)
        REFERENCES applications(id)
        ON DELETE CASCADE
);

CREATE TABLE reminders (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationships
    application_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    -- Reminder Information
    title VARCHAR(255) NOT NULL,
    description TEXT NULL,
    reminder_at DATETIME NOT NULL,
    status ENUM(
        'PENDING',
        'COMPLETED',
        'CANCELLED'
    ) NOT NULL DEFAULT 'PENDING',
    priority ENUM(
        'LOW',
        'MEDIUM',
        'HIGH'
    ) NOT NULL DEFAULT 'MEDIUM',
    notification_sent BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at DATETIME NULL,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    -- Foreign Keys
    CONSTRAINT fk_reminder_application
        FOREIGN KEY (application_id)
        REFERENCES applications(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_reminder_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);

CREATE TABLE activities (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationships
    application_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    -- Activity Information
    activity_type ENUM(
        'APPLICATION_CREATED',
        'APPLICATION_UPDATED',
        'STATUS_CHANGED',
        'NOTE_ADDED',
        'NOTE_UPDATED',
        'ATTACHMENT_UPLOADED',
        'ATTACHMENT_DELETED',
        'REMINDER_CREATED',
        'REMINDER_COMPLETED',
        'AI_MATCH_ANALYZED',
        'AI_COVER_LETTER_GENERATED',
        'AI_RESUME_SUGGESTED',
        'AI_INTERVIEW_GENERATED',
        'APPLICATION_DELETED'
    ) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NULL,
    metadata JSON NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Foreign Keys
    CONSTRAINT fk_activity_application
        FOREIGN KEY (application_id)
        REFERENCES applications(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_activity_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);

CREATE TABLE ai_generations (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    -- Relationships
    application_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    -- AI Information
    type ENUM(
        'MATCH_ANALYSIS',
        'COVER_LETTER',
        'RESUME_SUGGESTIONS',
        'INTERVIEW_QUESTIONS'
    ) NOT NULL,
    prompt LONGTEXT NOT NULL,
    result LONGTEXT NOT NULL,
    model VARCHAR(100) NOT NULL,
    tokens_used INT UNSIGNED DEFAULT 0,
    processing_time_ms INT UNSIGNED DEFAULT 0,
    -- Match Analysis Only
    match_score DECIMAL(5,2) NULL,
    -- Store structured data
    metadata JSON NULL,
    -- Audit
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Foreign Keys
    CONSTRAINT fk_ai_generation_application
        FOREIGN KEY (application_id)
        REFERENCES applications(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_ai_generation_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
);






-- =====================================================
-- 1. USERS
-- =====================================================
INSERT INTO users (
    email, password, full_name, avatar_url, headline, summary,
    skills, experience, target_roles, years_of_experience, is_active
) VALUES
(
    'alice.johnson@email.com',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', -- password: password
    'Alice Johnson',
    'https://cdn.example.com/avatars/alice.jpg',
    'Senior Full-Stack Developer | React & Node.js',
    'Passionate full-stack developer with 6+ years of experience building scalable web applications. Specialized in React, TypeScript, and Node.js ecosystems.',
    JSON_ARRAY('JavaScript', 'TypeScript', 'React', 'Node.js', 'PostgreSQL', 'AWS', 'Docker'),
    'Senior Software Engineer at TechCorp (2021–Present)\nFull-Stack Developer at StartupXYZ (2018–2021)',
    JSON_ARRAY('Senior Full-Stack Developer', 'Tech Lead', 'Staff Engineer'),
    6,
    TRUE
),
(
    'bob.smith@email.com',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Bob Smith',
    'https://cdn.example.com/avatars/bob.jpg',
    'Backend Engineer | Go & Distributed Systems',
    'Backend engineer focused on high-performance systems, microservices, and cloud infrastructure.',
    JSON_ARRAY('Go', 'Python', 'Kubernetes', 'gRPC', 'PostgreSQL', 'Redis', 'AWS'),
    'Backend Engineer at CloudScale (2020–Present)\nSoftware Engineer at DataPipe (2017–2020)',
    JSON_ARRAY('Senior Backend Engineer', 'Platform Engineer', 'SRE'),
    7,
    TRUE
),
(
    'carol.lee@email.com',
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Carol Lee',
    NULL,
    'Product Designer | UX/UI',
    'Product designer with a strong focus on user research and design systems.',
    JSON_ARRAY('Figma', 'User Research', 'Design Systems', 'Prototyping', 'HTML/CSS'),
    'Product Designer at DesignHub (2019–Present)\nUI Designer at CreativeStudio (2016–2019)',
    JSON_ARRAY('Senior Product Designer', 'Design Lead'),
    8,
    TRUE
);

-- =====================================================
-- 2. RESUMES
-- =====================================================
INSERT INTO resumes (
    user_id, title, version, file_name, file_url, mime_type, file_size,
    parsed_content, is_default
) VALUES
(
    1,
    'Alice Johnson - Full Stack Resume',
    'v3.2',
    'alice_johnson_fullstack_v3.pdf',
    'https://storage.example.com/resumes/alice_johnson_fullstack_v3.pdf',
    'application/pdf',
    245760,
    'Alice Johnson\nSenior Full-Stack Developer\n...\nSkills: JavaScript, TypeScript, React, Node.js...',
    TRUE
),
(
    1,
    'Alice Johnson - Backend Focus',
    'v1.1',
    'alice_johnson_backend.pdf',
    'https://storage.example.com/resumes/alice_johnson_backend.pdf',
    'application/pdf',
    198432,
    'Alice Johnson\nBackend-leaning Full-Stack Developer\n...',
    FALSE
),
(
    2,
    'Bob Smith - Backend Engineer',
    'v2.0',
    'bob_smith_backend.pdf',
    'https://storage.example.com/resumes/bob_smith_backend.pdf',
    'application/pdf',
    312000,
    'Bob Smith\nBackend Engineer specializing in Go and distributed systems...',
    TRUE
),
(
    3,
    'Carol Lee - Product Designer',
    'v4.1',
    'carol_lee_designer.pdf',
    'https://storage.example.com/resumes/carol_lee_designer.pdf',
    'application/pdf',
    278500,
    'Carol Lee\nProduct Designer\n...',
    TRUE
);

-- =====================================================
-- 3. APPLICATIONS
-- =====================================================
INSERT INTO applications (
    user_id, resume_id, company, position, job_url, job_description,
    location, work_type, employment_type,
    salary_min, salary_max, currency, source, priority, status,
    recruiter_name, recruiter_email, recruiter_linkedin,
    applied_date, interview_date, deadline, latest_match_score, is_favorite
) VALUES
-- Alice's applications
(
    1, 1,
    'Stripe', 'Senior Software Engineer',
    'https://stripe.com/jobs/listing/senior-software-engineer-123',
    'We are looking for a Senior Software Engineer to join our Payments Platform team...',
    'San Francisco, CA', 'HYBRID', 'FULL_TIME',
    180000.00, 230000.00, 'USD', 'LinkedIn', 'HIGH', 'INTERVIEW',
    'Sarah Kim', 'sarah.kim@stripe.com', 'https://linkedin.com/in/sarahkim',
    '2026-06-15', '2026-07-10 14:00:00', '2026-07-20', 87.50, TRUE
),
(
    1, 1,
    'Notion', 'Full-Stack Engineer',
    'https://notion.so/careers/full-stack-engineer',
    'Join Notion to build the future of productivity tools...',
    'Remote', 'REMOTE', 'FULL_TIME',
    160000.00, 200000.00, 'USD', 'Company Website', 'HIGH', 'PHONE_SCREEN',
    'Michael Torres', 'michael.torres@notion.so', NULL,
    '2026-06-20', NULL, '2026-07-25', 82.00, TRUE
),
(
    1, 2,
    'Datadog', 'Software Engineer - Backend',
    'https://careers.datadoghq.com/detail/12345',
    'Build and scale backend systems for monitoring and observability...',
    'New York, NY', 'HYBRID', 'FULL_TIME',
    170000.00, 220000.00, 'USD', 'Referral', 'MEDIUM', 'APPLIED',
    NULL, NULL, NULL,
    '2026-07-01', NULL, NULL, 74.25, FALSE
),
(
    1, 1,
    'Airbnb', 'Senior Frontend Engineer',
    'https://careers.airbnb.com/positions/123',
    'Work on the core booking experience used by millions...',
    'San Francisco, CA', 'HYBRID', 'FULL_TIME',
    175000.00, 225000.00, 'USD', 'LinkedIn', 'MEDIUM', 'WISHLIST',
    NULL, NULL, NULL,
    NULL, NULL, '2026-08-01', NULL, FALSE
),

-- Bob's applications
(
    2, 3,
    'Cloudflare', 'Senior Backend Engineer',
    'https://www.cloudflare.com/careers/jobs/123',
    'Help build the infrastructure that powers a better Internet...',
    'Remote', 'REMOTE', 'FULL_TIME',
    185000.00, 240000.00, 'USD', 'LinkedIn', 'HIGH', 'TECHNICAL_TEST',
    'James Chen', 'james.chen@cloudflare.com', 'https://linkedin.com/in/jameschen',
    '2026-06-10', '2026-07-05 10:00:00', '2026-07-15', 91.00, TRUE
),
(
    2, 3,
    'HashiCorp', 'Senior Software Engineer - Platform',
    'https://www.hashicorp.com/careers/123',
    'Work on Terraform, Vault, and Consul infrastructure...',
    'Remote', 'REMOTE', 'FULL_TIME',
    175000.00, 230000.00, 'USD', 'Company Website', 'HIGH', 'APPLIED',
    NULL, NULL, NULL,
    '2026-07-05', NULL, NULL, 88.75, TRUE
),
(
    2, 3,
    'Uber', 'Staff Software Engineer - Backend',
    'https://www.uber.com/careers/123',
    'Design and implement large-scale distributed systems...',
    'San Francisco, CA', 'HYBRID', 'FULL_TIME',
    220000.00, 280000.00, 'USD', 'Recruiter Outreach', 'MEDIUM', 'REJECTED',
    'Lisa Wong', 'lisa.wong@uber.com', NULL,
    '2026-05-20', NULL, NULL, 79.50, FALSE
),

-- Carol's applications
(
    3, 4,
    'Figma', 'Senior Product Designer',
    'https://www.figma.com/careers/123',
    'Shape the future of collaborative design tools...',
    'San Francisco, CA', 'HYBRID', 'FULL_TIME',
    160000.00, 200000.00, 'USD', 'LinkedIn', 'HIGH', 'OFFER',
    'Emma Rodriguez', 'emma.rodriguez@figma.com', 'https://linkedin.com/in/emmarodriguez',
    '2026-05-15', '2026-06-28 15:30:00', '2026-07-10', 94.00, TRUE
),
(
    3, 4,
    'Linear', 'Product Designer',
    'https://linear.app/careers/product-designer',
    'Design the next generation of project management tools...',
    'Remote', 'REMOTE', 'FULL_TIME',
    140000.00, 175000.00, 'USD', 'Company Website', 'MEDIUM', 'INTERVIEW',
    NULL, NULL, NULL,
    '2026-06-25', '2026-07-18 11:00:00', NULL, 85.50, TRUE
),
(
    3, 4,
    'Spotify', 'Senior UX Designer',
    'https://www.lifeatspotify.com/jobs/123',
    'Improve the listening experience for millions of users...',
    'New York, NY', 'HYBRID', 'FULL_TIME',
    150000.00, 190000.00, 'USD', 'LinkedIn', 'LOW', 'GHOSTED',
    NULL, NULL, NULL,
    '2026-04-10', NULL, NULL, 71.00, FALSE
);

-- =====================================================
-- 4. APPLICATION NOTES
-- =====================================================
INSERT INTO application_notes (application_id, user_id, content) VALUES
(1, 1, 'Had a great initial call with Sarah. Team seems collaborative. Next step is system design interview.'),
(1, 1, 'Prepared system design for payments pipeline. Reviewed Stripe API docs and rate limiting strategies.'),
(2, 1, 'Phone screen went well. They liked my React + TypeScript experience. Waiting for take-home assignment.'),
(5, 2, 'Technical test is a take-home: build a rate limiter in Go. Due in 5 days.'),
(5, 2, 'Submitted the rate limiter solution. Used token bucket + Redis. Feels solid.'),
(8, 3, 'Received offer! Base $185k + equity. Need to negotiate signing bonus and remote flexibility.'),
(9, 3, 'First interview with hiring manager was excellent. Design exercise is next week.');

-- =====================================================
-- 5. ATTACHMENTS
-- =====================================================
INSERT INTO attachments (
    application_id, type, original_file_name, stored_file_name,
    file_url, mime_type, extension, file_size
) VALUES
(1, 'RESUME', 'alice_johnson_fullstack_v3.pdf', 'att_1_resume_20260615.pdf',
 'https://storage.example.com/attachments/att_1_resume_20260615.pdf', 'application/pdf', 'pdf', 245760),
(1, 'COVER_LETTER', 'stripe_cover_letter.pdf', 'att_1_cover_20260615.pdf',
 'https://storage.example.com/attachments/att_1_cover_20260615.pdf', 'application/pdf', 'pdf', 89400),
(2, 'RESUME', 'alice_johnson_fullstack_v3.pdf', 'att_2_resume_20260620.pdf',
 'https://storage.example.com/attachments/att_2_resume_20260620.pdf', 'application/pdf', 'pdf', 245760),
(5, 'RESUME', 'bob_smith_backend.pdf', 'att_5_resume_20260610.pdf',
 'https://storage.example.com/attachments/att_5_resume_20260610.pdf', 'application/pdf', 'pdf', 312000),
(5, 'OTHER', 'rate_limiter_solution.zip', 'att_5_solution_20260708.zip',
 'https://storage.example.com/attachments/att_5_solution_20260708.zip', 'application/zip', 'zip', 156800),
(8, 'RESUME', 'carol_lee_designer.pdf', 'att_8_resume_20260515.pdf',
 'https://storage.example.com/attachments/att_8_resume_20260515.pdf', 'application/pdf', 'pdf', 278500),
(8, 'PORTFOLIO', 'carol_portfolio_2026.pdf', 'att_8_portfolio_20260515.pdf',
 'https://storage.example.com/attachments/att_8_portfolio_20260515.pdf', 'application/pdf', 'pdf', 4200000);

-- =====================================================
-- 6. REMINDERS
-- =====================================================
INSERT INTO reminders (
    application_id, user_id, title, description,
    reminder_at, status, priority, notification_sent, completed_at
) VALUES
(1, 1, 'Prepare system design interview', 'Review payments architecture and CAP theorem examples',
 '2026-07-09 09:00:00', 'COMPLETED', 'HIGH', TRUE, '2026-07-09 08:45:00'),
(1, 1, 'Send thank-you email after interview', NULL,
 '2026-07-10 18:00:00', 'PENDING', 'MEDIUM', FALSE, NULL),
(2, 1, 'Follow up on phone screen', 'If no response by July 15, send polite follow-up',
 '2026-07-15 10:00:00', 'PENDING', 'MEDIUM', FALSE, NULL),
(5, 2, 'Submit take-home assignment', 'Rate limiter in Go – deadline July 12',
 '2026-07-11 20:00:00', 'COMPLETED', 'HIGH', TRUE, '2026-07-08 16:30:00'),
(5, 2, 'Prepare for onsite interviews', 'Expect system design + coding + behavioral',
 '2026-07-20 09:00:00', 'PENDING', 'HIGH', FALSE, NULL),
(8, 3, 'Respond to offer', 'Deadline to accept/reject is July 10',
 '2026-07-09 12:00:00', 'PENDING', 'HIGH', FALSE, NULL),
(9, 3, 'Design exercise prep', 'Review Linear’s design system and recent product updates',
 '2026-07-17 09:00:00', 'PENDING', 'HIGH', FALSE, NULL);

-- =====================================================
-- 7. ACTIVITIES
-- =====================================================
INSERT INTO activities (
    application_id, user_id, activity_type, title, description, metadata
) VALUES
(1, 1, 'APPLICATION_CREATED', 'Application created', 'Added Stripe Senior Software Engineer to tracker',
 JSON_OBJECT('source', 'LinkedIn')),
(1, 1, 'STATUS_CHANGED', 'Status changed to APPLIED', 'Moved from WISHLIST to APPLIED',
 JSON_OBJECT('from', 'WISHLIST', 'to', 'APPLIED')),
(1, 1, 'STATUS_CHANGED', 'Status changed to PHONE_SCREEN', 'Recruiter scheduled initial call',
 JSON_OBJECT('from', 'APPLIED', 'to', 'PHONE_SCREEN')),
(1, 1, 'STATUS_CHANGED', 'Status changed to INTERVIEW', 'Passed phone screen, moving to onsite loop',
 JSON_OBJECT('from', 'PHONE_SCREEN', 'to', 'INTERVIEW')),
(1, 1, 'NOTE_ADDED', 'Note added', 'Had a great initial call with Sarah...',
 NULL),
(1, 1, 'AI_MATCH_ANALYZED', 'AI match analysis completed', 'Match score: 87.5%',
 JSON_OBJECT('score', 87.5, 'model', 'gpt-4o')),
(2, 1, 'APPLICATION_CREATED', 'Application created', 'Added Notion Full-Stack Engineer',
 NULL),
(2, 1, 'STATUS_CHANGED', 'Status changed to PHONE_SCREEN', NULL,
 JSON_OBJECT('from', 'APPLIED', 'to', 'PHONE_SCREEN')),
(5, 2, 'APPLICATION_CREATED', 'Application created', 'Added Cloudflare Senior Backend Engineer',
 NULL),
(5, 2, 'STATUS_CHANGED', 'Status changed to TECHNICAL_TEST', 'Received take-home assignment',
 JSON_OBJECT('from', 'APPLIED', 'to', 'TECHNICAL_TEST')),
(5, 2, 'ATTACHMENT_UPLOADED', 'Attachment uploaded', 'Uploaded rate limiter solution',
 JSON_OBJECT('filename', 'rate_limiter_solution.zip')),
(8, 3, 'APPLICATION_CREATED', 'Application created', 'Added Figma Senior Product Designer',
 NULL),
(8, 3, 'STATUS_CHANGED', 'Status changed to OFFER', 'Received formal offer letter',
 JSON_OBJECT('from', 'INTERVIEW', 'to', 'OFFER', 'base_salary', 185000)),
(8, 3, 'AI_COVER_LETTER_GENERATED', 'AI cover letter generated', 'Generated tailored cover letter',
 JSON_OBJECT('model', 'gpt-4o'));

-- =====================================================
-- 8. AI GENERATIONS
-- =====================================================
INSERT INTO ai_generations (
    application_id, user_id, type, prompt, result, model,
    tokens_used, processing_time_ms, match_score, metadata
) VALUES
(
    1, 1, 'MATCH_ANALYSIS',
    'Analyze how well this resume matches the job description for Senior Software Engineer at Stripe...',
    'Overall Match Score: 87.5%\n\nStrengths:\n- Strong React + TypeScript experience aligns with frontend needs\n- Node.js backend experience is relevant\n- AWS and Docker skills match infrastructure requirements\n\nGaps:\n- Limited explicit payments domain experience\n- Could highlight more distributed systems work\n\nRecommendations:\n- Emphasize any previous fintech or high-throughput system experience\n- Add metrics around latency/reliability if available',
    'gpt-4o', 1850, 2340, 87.50,
    JSON_OBJECT('strengths', JSON_ARRAY('React', 'TypeScript', 'Node.js', 'AWS'), 'gaps', JSON_ARRAY('Payments domain'))
),
(
    1, 1, 'COVER_LETTER',
    'Write a professional cover letter for Senior Software Engineer at Stripe based on the resume and job description...',
    'Dear Hiring Manager,\n\nI am writing to express my strong interest in the Senior Software Engineer role on the Payments Platform team at Stripe...\n\n[Full generated cover letter content]',
    'gpt-4o', 920, 1870, NULL,
    JSON_OBJECT('tone', 'professional', 'length', 'medium')
),
(
    5, 2, 'MATCH_ANALYSIS',
    'Analyze resume match for Senior Backend Engineer at Cloudflare...',
    'Overall Match Score: 91.0%\n\nExcellent alignment with Go, distributed systems, and infrastructure experience...',
    'gpt-4o', 1620, 2100, 91.00,
    JSON_OBJECT('strengths', JSON_ARRAY('Go', 'Kubernetes', 'Distributed systems'))
),
(
    5, 2, 'INTERVIEW_QUESTIONS',
    'Generate likely interview questions for Senior Backend Engineer at Cloudflare focusing on networking and distributed systems...',
    '1. How would you design a global rate limiting system?\n2. Explain how Cloudflare Workers achieve low latency at the edge...\n3. Describe a time you debugged a complex production incident involving cascading failures...',
    'gpt-4o', 1450, 1980, NULL,
    JSON_OBJECT('categories', JSON_ARRAY('System Design', 'Networking', 'Behavioral'))
),
(
    8, 3, 'MATCH_ANALYSIS',
    'Analyze product designer resume against Figma Senior Product Designer role...',
    'Overall Match Score: 94.0%\n\nVery strong match. Deep experience with design systems and collaborative tools is highly relevant...',
    'gpt-4o', 1380, 1750, 94.00,
    JSON_OBJECT('strengths', JSON_ARRAY('Design Systems', 'Figma expertise', 'User Research'))
),
(
    8, 3, 'COVER_LETTER',
    'Generate a cover letter for Senior Product Designer at Figma...',
    'Dear Figma Hiring Team,\n\nAs a long-time admirer and daily user of Figma, I am thrilled to apply for the Senior Product Designer position...',
    'gpt-4o', 880, 1620, NULL,
    JSON_OBJECT('tone', 'enthusiastic', 'length', 'medium')
),
(
    2, 1, 'RESUME_SUGGESTIONS',
    'Suggest improvements to the resume for the Notion Full-Stack Engineer role...',
    '1. Move the most relevant projects (collaborative tools, real-time features) higher\n2. Quantify impact of previous work (e.g. reduced load time by X%)\n3. Add keywords: real-time collaboration, CRDTs, offline-first...',
    'gpt-4o', 1100, 1540, NULL,
    JSON_OBJECT('suggestions_count', 5)
);