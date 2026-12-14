-- SBI Life Bima Kahani: illustrative relational database schema
-- Demo schema only. Review with security, privacy, legal and compliance teams
-- before using any real customer, policy or advisor data.

CREATE DATABASE IF NOT EXISTS bima_kahani;
USE bima_kahani;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    age TINYINT UNSIGNED,
    occupation VARCHAR(100),
    family_status VARCHAR(80),
    preferred_language VARCHAR(20) NOT NULL DEFAULT 'English',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE stories (
    story_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    policy_type VARCHAR(80) NOT NULL,
    story_language VARCHAR(20) NOT NULL,
    completion_percent TINYINT UNSIGNED NOT NULL DEFAULT 0,
    status ENUM('Started','In progress','Completed') NOT NULL DEFAULT 'Started',
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_stories_customer
      FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT chk_story_completion CHECK (completion_percent BETWEEN 0 AND 100)
);

CREATE TABLE advisor_activity (
    activity_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    advisor_name VARCHAR(120) NOT NULL,
    activity_status ENUM('Assigned','Explaining','Follow-up','Review','Completed') NOT NULL,
    notes VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_activity_customer
      FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE understanding_checks (
    check_id INT PRIMARY KEY AUTO_INCREMENT,
    story_id INT NOT NULL,
    score TINYINT UNSIGNED,
    total_questions TINYINT UNSIGNED NOT NULL,
    acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
    checked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_check_story
      FOREIGN KEY (story_id) REFERENCES stories(story_id),
    CONSTRAINT chk_check_score CHECK (score <= total_questions)
);

-- Sample data only
INSERT INTO customers (full_name, age, occupation, family_status, preferred_language) VALUES
('Rohan Mehta',27,'Software Engineer','Married, one child','Hindi'),
('Ananya Deshmukh',32,'Teacher','Married, no children','Marathi'),
('Karthik S.',29,'Business Owner','Supporting parents','Tamil'),
('Mousumi Roy',35,'Consultant','Married, one child','Bengali'),
('Aarav Sharma',41,'Government Employee','Married, two children','English');

INSERT INTO stories (customer_id, policy_type, story_language, completion_percent, status) VALUES
(1,'Term Life','Hindi',100,'Completed'),
(2,'Child Plan','Marathi',75,'In progress'),
(3,'Savings Plan','Tamil',50,'In progress'),
(4,'Term Life','Bengali',25,'Started'),
(5,'Retirement Plan','English',100,'Completed');

INSERT INTO advisor_activity (customer_id, advisor_name, activity_status, notes) VALUES
(1,'Priya Nair','Completed','Story reviewed with customer'),
(2,'Amit Kulkarni','Follow-up','Schedule a follow-up explanation'),
(3,'Priya Nair','Explaining','Review policy conditions'),
(4,'Sourav Das','Assigned','Story shared in preferred language'),
(5,'Neha Singh','Review','Customer requested clarification');

-- QUERY 1: Customer story progress
SELECT c.full_name, c.preferred_language, s.policy_type,
       s.completion_percent, s.status
FROM customers AS c
JOIN stories AS s ON s.customer_id = c.customer_id
ORDER BY s.completion_percent DESC;

-- QUERY 2: Stories that are not yet complete
SELECT c.full_name, s.policy_type, s.completion_percent, s.status
FROM customers AS c
JOIN stories AS s ON s.customer_id = c.customer_id
WHERE s.completion_percent < 100
ORDER BY s.completion_percent ASC;

-- QUERY 3: Customer distribution by preferred language
SELECT preferred_language, COUNT(*) AS customer_count
FROM customers
GROUP BY preferred_language
ORDER BY customer_count DESC;

-- QUERY 4: Advisor follow-up queue
SELECT c.full_name, a.advisor_name, a.activity_status, a.created_at
FROM advisor_activity AS a
JOIN customers AS c ON c.customer_id = a.customer_id
WHERE a.activity_status IN ('Assigned','Follow-up','Review')
ORDER BY a.created_at DESC;

-- QUERY 5: Average understanding score by story
SELECT s.story_id, c.full_name,
       ROUND(AVG(100.0 * u.score / NULLIF(u.total_questions,0)), 1) AS understanding_percent
FROM understanding_checks AS u
JOIN stories AS s ON s.story_id = u.story_id
JOIN customers AS c ON c.customer_id = s.customer_id
GROUP BY s.story_id, c.full_name;
