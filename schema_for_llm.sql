-- HMDA 2017 New Jersey Mortgage Application Database Schema
-- This database contains home mortgage disclosure act data for NJ
-- CRITICAL: The ONLY correct column names in Application are:
-- application_id, applicant_income_000s, loan_amount_000s, respondent_id,
-- sequence_number, action_taken, location_id, agency_code, property_type,
-- owner_occupancy, as_of_year, applicant_ethnicity, applicant_sex,
-- loan_type, loan_purpose, preapproval, purchaser_type, hoepa_status,
-- lien_status, edit_status, rate_spread, application_date_indicator
-- DO NOT use any other column names. loan_amount_000s is the loan amount. NOT application_amount_000s.
-- loan_amount_000s is the loan amount. applicant_income_000s is the income.
-- NEVER aggregate on application_id or any other ID column.
CREATE TABLE LoanType (
    loan_type INT PRIMARY KEY,
    loan_type_name TEXT
);

CREATE TABLE LoanPurpose (
    loan_purpose INT PRIMARY KEY,
    loan_purpose_name TEXT
);

CREATE TABLE Action (
    action_taken INT PRIMARY KEY,
    action_taken_name TEXT
);

CREATE TABLE PropertyType (
    property_type INT PRIMARY KEY,
    property_type_name TEXT
);

CREATE TABLE OwnerOccupancy (
    owner_occupancy INT PRIMARY KEY,
    owner_occupancy_name TEXT
);

CREATE TABLE Preapproval (
    preapproval INT PRIMARY KEY,
    preapproval_name TEXT
);

CREATE TABLE PurchaserType (
    purchaser_type INT PRIMARY KEY,
    purchaser_type_name TEXT
);

CREATE TABLE HoepaStatus (
    hoepa_status INT PRIMARY KEY,
    hoepa_status_name TEXT
);

CREATE TABLE LienStatus (
    lien_status INT PRIMARY KEY,
    lien_status_name TEXT
);

CREATE TABLE Institution (
    agency_name TEXT,
    agency_abbr TEXT,
    agency_code INT PRIMARY KEY
);

CREATE TABLE State (
    state_code INT PRIMARY KEY,
    state_name TEXT,
    state_abbr TEXT
);

CREATE TABLE County (
    county_code INT PRIMARY KEY,
    county_name TEXT
);

CREATE TABLE Msamd (
    msamd INT PRIMARY KEY,
    msamd_name TEXT
);

CREATE TABLE Location (
    location_id SERIAL PRIMARY KEY,
    county_code INT,
    msamd INT,
    state_code INT,
    census_tract FLOAT,
    population INT,
    minority_population FLOAT,
    hud_median_family_income FLOAT,
    tract_to_msamd_income FLOAT,
    number_of_owner_occupied_units INT,
    number_of_1_to_4_family_units INT
);

CREATE TABLE Sex (
    sex INT PRIMARY KEY,
    sex_name TEXT
);

CREATE TABLE Ethnicity (
    ethnicity INT PRIMARY KEY,
    ethnicity_name TEXT
);

CREATE TABLE RaceName (
    race INT PRIMARY KEY,
    race_name TEXT
);

CREATE TABLE DenialReasonName (
    denial_reason INT PRIMARY KEY,
    denial_reason_name TEXT
);

CREATE TABLE DenialReason (
    application_id INT,
    denial_reason INT,
    denial_reason_col INT
);

CREATE TABLE ApplicantRace (
    application_id INT,
    race INT,
    race_col INT
);

CREATE TABLE Coapplicant (
    application_id INT PRIMARY KEY,
    sex INT,
    ethnicity INT
);

CREATE TABLE CoapplicantRace (
    application_id INT,
    race INT,
    race_col INT
);

-- The main application table
-- loan_amount_000s is in thousands of dollars
-- applicant_income_000s is in thousands of dollars
CREATE TABLE Application (
    application_id INT PRIMARY KEY,
    applicant_income_000s INT,       -- income in thousands
    respondent_id TEXT,
    sequence_number INT,
    action_taken INT REFERENCES Action(action_taken),
    location_id INT REFERENCES Location(location_id),
    agency_code INT REFERENCES Institution(agency_code),
    property_type INT REFERENCES PropertyType(property_type),
    owner_occupancy INT REFERENCES OwnerOccupancy(owner_occupancy),
    as_of_year INT,
    loan_amount_000s INT,            -- loan amount in thousands
    applicant_ethnicity INT,
    applicant_sex INT,
    loan_type INT REFERENCES LoanType(loan_type),
    loan_purpose INT REFERENCES LoanPurpose(loan_purpose),
    preapproval INT REFERENCES Preapproval(preapproval),
    purchaser_type INT REFERENCES PurchaserType(purchaser_type),
    hoepa_status INT REFERENCES HoepaStatus(hoepa_status),
    lien_status INT REFERENCES LienStatus(lien_status),
    edit_status INT,
    rate_spread FLOAT,
    application_date_indicator INT
);

-- Sample data so LLM understands the values
INSERT INTO LoanType VALUES
    (1, 'Conventional'),
    (2, 'FHA-insured'),
    (3, 'VA-guaranteed'),
    (4, 'FSA/RHS-guaranteed');

INSERT INTO Action VALUES
    (1, 'Loan originated'),
    (2, 'Application approved but not accepted'),
    (3, 'Application denied by financial institution'),
    (4, 'Application withdrawn by applicant'),
    (5, 'File closed for incompleteness'),
    (6, 'Loan purchased by the institution'),
    (7, 'Preapproval request denied'),
    (8, 'Preapproval request approved but not accepted');

INSERT INTO LoanPurpose VALUES
    (1, 'Home purchase'),
    (2, 'Home improvement'),
    (3, 'Refinancing');

INSERT INTO PropertyType VALUES
    (1, 'One-to-four family dwelling'),
    (2, 'Manufactured housing'),
    (3, 'Multifamily dwelling');

INSERT INTO OwnerOccupancy VALUES
    (1, 'Owner-occupied as a principal dwelling'),
    (2, 'Not owner-occupied'),
    (3, 'Not applicable');

INSERT INTO DenialReasonName VALUES
    (1, 'Debt-to-income ratio'),
    (2, 'Employment history'),
    (3, 'Credit history'),
    (4, 'Collateral'),
    (5, 'Insufficient cash'),
    (6, 'Unverifiable information'),
    (7, 'Credit application incomplete'),
    (8, 'Mortgage insurance denied'),
    (9, 'Other');
  