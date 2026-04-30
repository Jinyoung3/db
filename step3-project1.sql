CREATE TABLE Preliminary (
    as_of_year TEXT,
    respondent_id TEXT,
    agency_name TEXT,
    agency_abbr TEXT,
    agency_code TEXT,
    loan_type_name TEXT,
    loan_type TEXT,
    property_type_name TEXT,
    property_type TEXT,
    loan_purpose_name TEXT,
    loan_purpose TEXT,
    owner_occupancy_name TEXT,
    owner_occupancy TEXT,
    loan_amount TEXT,
    preapproval_name TEXT,
    preapproval TEXT,
    action_taken_name TEXT,
    action_taken TEXT,
    msamd_name TEXT,
    msamd TEXT,
    state_name TEXT,
    state_abbr TEXT,
    state_code TEXT,
    county_name TEXT,
    county_code TEXT,
    census_tract TEXT,
    applicant_ethnicity_name TEXT,
    applicant_ethnicity TEXT,
    co_applicant_ethnicity_name TEXT,
    co_applicant_ethnicity TEXT,
    applicant_race_name_1 TEXT,
    applicant_race_1 TEXT,
    applicant_race_name_2 TEXT,
    applicant_race_2 TEXT,
    applicant_race_name_3 TEXT,
    applicant_race_3 TEXT,
    applicant_race_name_4 TEXT,
    applicant_race_4 TEXT,
    applicant_race_name_5 TEXT,
    applicant_race_5 TEXT,
    co_applicant_race_name_1 TEXT,
    co_applicant_race_1 TEXT,
    co_applicant_race_name_2 TEXT,
    co_applicant_race_2 TEXT,
    co_applicant_race_name_3 TEXT,
    co_applicant_race_3 TEXT,
    co_applicant_race_name_4 TEXT,
    co_applicant_race_4 TEXT,
    co_applicant_race_name_5 TEXT,
    co_applicant_race_5 TEXT,
    applicant_sex_name TEXT,
    applicant_sex TEXT,
    co_applicant_sex_name TEXT,
    co_applicant_sex TEXT,
    applicant_income_000s TEXT,
    purchaser_type_name TEXT,
    purchaser_type TEXT,
    denial_reason_name_1 TEXT,
    denial_reason_1 TEXT,
    denial_reason_name_2 TEXT,
    denial_reason_2 TEXT,
    denial_reason_name_3 TEXT,
    denial_reason_3 TEXT,
    rate_spread TEXT,
    hoepa_status_name TEXT,
    hoepa_status TEXT,
    lien_status_name TEXT,
    lien_status TEXT,
    edit_status_name TEXT,
    edit_status TEXT,
    sequence_number TEXT,
    population TEXT,
    minority_population TEXT,
    hud_median_family_income TEXT,
    tract_to_msamd_income TEXT,
    number_of_owner_occupied_units TEXT,
    number_of_1_to_4_family_units TEXT,
    application_date_indicator TEXT
);
\copy Preliminary FROM 'hmda_2017_nj_all-records_labels.csv' WITH (FORMAT csv, HEADER true, NULL '');
ALTER TABLE Preliminary ADD COLUMN ID SERIAL PRIMARY KEY;


CREATE TABLE ApplicantRace (
    application_id INT,
    race INT,
    race_col INT
);

CREATE TABLE RaceName (
    race INT,
    race_name TEXT,
    PRIMARY KEY (race)
);

CREATE TABLE Sex (
    sex INT,
    sex_name TEXT,
    PRIMARY KEY (sex)
);

CREATE TABLE Ethnicity (
    ethnicity INT,
    ethnicity_name TEXT,
    PRIMARY KEY (ethnicity)
);

CREATE TABLE Location (
    location_id SERIAL,
    county_code INT,
    msamd INT,
    state_code INT,
    census_tract FLOAT(53),
    population INT,
    minority_population FLOAT(53),
    hud_median_family_income FLOAT(53),
    tract_to_msamd_income FLOAT(53),
    number_of_owner_occupied_units INT,
    number_of_1_to_4_family_units INT,
    PRIMARY KEY (location_id)
);

CREATE TABLE County (
    county_code INT,
    county_name TEXT,
    PRIMARY KEY (county_code)
);

CREATE TABLE Msamd (
    msamd INT,
    msamd_name TEXT,
    PRIMARY KEY (msamd)
);

CREATE TABLE State (
    state_code INT,
    state_name TEXT,
    state_abbr TEXT,
    PRIMARY KEY (state_code)
);


CREATE TABLE Coapplicant (
    application_id INT,
    sex INT,
    ethnicity INT,
    PRIMARY KEY (application_id)
);

CREATE TABLE CoapplicantRace (
    application_id INT,
    race INT,
    race_col INT
);


CREATE TABLE Institution (
    agency_name TEXT,
    agency_abbr TEXT,
    agency_code INT,
    PRIMARY KEY (agency_code)
);



CREATE TABLE PropertyType (
    property_type INT,
    property_type_name TEXT,
    PRIMARY KEY (property_type)
);

CREATE TABLE OwnerOccupancy (
    owner_occupancy INT,
    owner_occupancy_name TEXT,
    PRIMARY KEY (owner_occupancy)
);

CREATE TABLE Action (
    action_taken INT,
    action_taken_name TEXT,
    PRIMARY KEY (action_taken)
);

CREATE TABLE LoanType (
    loan_type INT,
    loan_type_name TEXT,
    PRIMARY KEY (loan_type)
);

CREATE TABLE LoanPurpose (
    loan_purpose INT,
    loan_purpose_name TEXT,
    PRIMARY KEY (loan_purpose)
);

CREATE TABLE Preapproval (
    preapproval INT,
    preapproval_name TEXT,
    PRIMARY KEY (preapproval)
);

CREATE TABLE PurchaserType (
    purchaser_type INT,
    purchaser_type_name TEXT,
    PRIMARY KEY (purchaser_type)
);

CREATE TABLE HoepaStatus (
    hoepa_status INT,
    hoepa_status_name TEXT,
    PRIMARY KEY (hoepa_status)
);

CREATE TABLE LienStatus (
    lien_status INT,
    lien_status_name TEXT,
    PRIMARY KEY (lien_status)
);

CREATE TABLE EditStatus (
    edit_status INT,
    edit_status_name TEXT,
    PRIMARY KEY (edit_status)
);

CREATE TABLE DenialReason (
    application_id INT,
    denial_reason INT,
    denial_reason_col INT
);



CREATE TABLE DenialReasonName (
    denial_reason INT,
    denial_reason_name TEXT
);

CREATE TABLE Application (
    application_id INT,
    applicant_income_000s INT,
    respondent_id TEXT,
    sequence_number INT,
    action_taken INT,
    location_id INT,
    agency_code INT,
    property_type INT,
    owner_occupancy INT,
    as_of_year INT,
    loan_amount_000s INT,
    applicant_ethnicity INT,
    applicant_sex INT,
    loan_type INT,
    loan_purpose INT,
    preapproval INT,
    purchaser_type INT,
    hoepa_status INT,
    lien_status INT,
    edit_status INT,
    rate_spread float(53),
    application_date_indicator INT,

    PRIMARY KEY (application_id),
    FOREIGN KEY (loan_type) REFERENCES LoanType(loan_type),
    FOREIGN KEY (loan_purpose) REFERENCES LoanPurpose(loan_purpose),
    FOREIGN KEY (preapproval) REFERENCES Preapproval(preapproval),
    FOREIGN KEY (purchaser_type) REFERENCES PurchaserType(purchaser_type),
    FOREIGN KEY (hoepa_status) REFERENCES HoepaStatus(hoepa_status),
    FOREIGN KEY (lien_status) REFERENCES LienStatus(lien_status),
    FOREIGN KEY (edit_status) REFERENCES EditStatus(edit_status),
    FOREIGN KEY (action_taken) REFERENCES Action(action_taken)
);


-- temporary table, ignore
CREATE TABLE RaceLookup (
    race INT,
    race_name TEXT
);

INSERT INTO RaceLookup (race, race_name) SELECT DISTINCT applicant_race_1::INT, applicant_race_name_1 FROM Preliminary WHERE applicant_race_1 IS NOT NULL AND applicant_race_1 <> '';
INSERT INTO RaceLookup (race, race_name) SELECT DISTINCT applicant_race_2::INT, applicant_race_name_2 FROM Preliminary WHERE applicant_race_2 IS NOT NULL AND applicant_race_2 <> '';
INSERT INTO RaceLookup (race, race_name) SELECT DISTINCT applicant_race_3::INT, applicant_race_name_3 FROM Preliminary WHERE applicant_race_3 IS NOT NULL AND applicant_race_3 <> '';
INSERT INTO RaceLookup (race, race_name) SELECT DISTINCT applicant_race_4::INT, applicant_race_name_4 FROM Preliminary WHERE applicant_race_4 IS NOT NULL AND applicant_race_4 <> '';
INSERT INTO RaceLookup (race, race_name) SELECT DISTINCT applicant_race_5::INT, applicant_race_name_5 FROM Preliminary WHERE applicant_race_5 IS NOT NULL AND applicant_race_5 <> '';

INSERT INTO RaceName (race, race_name) SELECT DISTINCT race, race_name FROM RaceLookup WHERE race IS NOT NULL;
INSERT INTO Sex (sex, sex_name) SELECT DISTINCT applicant_sex::INT, applicant_sex_name FROM Preliminary WHERE applicant_sex IS NOT NULL AND applicant_sex <> '';
INSERT INTO Ethnicity (ethnicity, ethnicity_name) SELECT DISTINCT applicant_ethnicity::INT, applicant_ethnicity_name FROM Preliminary WHERE applicant_ethnicity IS NOT NULL AND applicant_ethnicity <> '';
INSERT INTO Preapproval (preapproval, preapproval_name) SELECT DISTINCT preapproval::INT, preapproval_name FROM Preliminary WHERE preapproval IS NOT NULL AND preapproval <> '';
INSERT INTO Action (action_taken, action_taken_name) SELECT DISTINCT action_taken::INT, action_taken_name FROM Preliminary WHERE action_taken IS NOT NULL AND action_taken <> '';
INSERT INTO OwnerOccupancy (owner_occupancy, owner_occupancy_name) SELECT DISTINCT owner_occupancy::INT, owner_occupancy_name FROM Preliminary WHERE owner_occupancy IS NOT NULL AND owner_occupancy <> '';
INSERT INTO PurchaserType (purchaser_type, purchaser_type_name) SELECT DISTINCT purchaser_type::INT, purchaser_type_name FROM Preliminary WHERE purchaser_type IS NOT NULL AND purchaser_type <> '';
INSERT INTO EditStatus (edit_status, edit_status_name) SELECT DISTINCT edit_status::INT, edit_status_name FROM Preliminary WHERE edit_status IS NOT NULL AND edit_status <> '';
INSERT INTO HoepaStatus (hoepa_status, hoepa_status_name) SELECT DISTINCT hoepa_status::INT, hoepa_status_name FROM Preliminary WHERE hoepa_status IS NOT NULL AND hoepa_status <> '';
INSERT INTO PropertyType (property_type, property_type_name) SELECT DISTINCT property_type::INT, property_type_name FROM Preliminary WHERE property_type IS NOT NULL and property_type <> '';
INSERT INTO Institution (agency_name, agency_abbr, agency_code) SELECT DISTINCT agency_name, agency_abbr, agency_code::INT FROM Preliminary WHERE agency_code IS NOT NULL and agency_code <> '';


--temporary table, ignore
CREATE TABLE DenialReasonLookup (
    denial_reason INT,
    denial_reason_name TEXT
);

INSERT INTO DenialReasonLookup (denial_reason, denial_reason_name) SELECT DISTINCT denial_reason_1::INT, denial_reason_name_1 FROM Preliminary WHERE denial_reason_1 IS NOT NULL AND denial_reason_1 <> '';
INSERT INTO DenialReasonLookup (denial_reason, denial_reason_name) SELECT DISTINCT denial_reason_2::INT, denial_reason_name_2 FROM Preliminary WHERE denial_reason_2 IS NOT NULL AND denial_reason_2 <> '';
INSERT INTO DenialReasonLookup (denial_reason, denial_reason_name) SELECT DISTINCT denial_reason_3::INT, denial_reason_name_3 FROM Preliminary WHERE denial_reason_3 IS NOT NULL AND denial_reason_3 <> '';
INSERT INTO DenialReason (application_id, denial_reason, denial_reason_col) SELECT ID, denial_reason_1::INT, 1 FROM Preliminary WHERE denial_reason_1 IS NOT NULL AND denial_reason_1 <> '';
INSERT INTO DenialReason (application_id, denial_reason, denial_reason_col) SELECT ID, denial_reason_2::INT, 2 FROM Preliminary WHERE denial_reason_2 IS NOT NULL AND denial_reason_2 <> '';
INSERT INTO DenialReason (application_id, denial_reason, denial_reason_col) SELECT ID, denial_reason_3::INT, 3 FROM Preliminary WHERE denial_reason_3 IS NOT NULL AND denial_reason_3 <> '';

INSERT INTO DenialReasonName (denial_reason, denial_reason_name) SELECT DISTINCT denial_reason, denial_reason_name FROM DenialReasonLookup;
INSERT INTO LoanType (loan_type, loan_type_name) SELECT DISTINCT loan_type::INT, loan_type_name FROM Preliminary WHERE loan_type IS NOT NULL;
INSERT INTO LoanPurpose (loan_purpose, loan_purpose_name) SELECT DISTINCT loan_purpose::INT, loan_purpose_name FROM Preliminary WHERE loan_purpose IS NOT NULL;
INSERT INTO LienStatus (lien_status, lien_status_name) SELECT DISTINCT lien_status::INT, lien_status_name FROM Preliminary WHERE lien_status IS NOT NULL;
INSERT INTO State (state_code, state_name, state_abbr) SELECT DISTINCT state_code::INT, state_name, state_abbr FROM Preliminary WHERE state_code IS NOT NULL;
INSERT INTO County (county_code, county_name) SELECT DISTINCT county_code::INT, county_name FROM Preliminary WHERE county_code IS NOT NULL AND county_code <> '';
INSERT INTO Msamd (msamd, msamd_name) SELECT DISTINCT msamd::INT, msamd_name FROM Preliminary WHERE msamd IS NOT NULL AND msamd <> '';

INSERT INTO ApplicantRace (application_id, race, race_col) SELECT ID, applicant_race_1::INT, 1 FROM Preliminary WHERE applicant_race_1 IS NOT NULL AND applicant_race_1 <> '';
INSERT INTO ApplicantRace (application_id, race, race_col) SELECT ID, applicant_race_2::INT, 2 FROM Preliminary WHERE applicant_race_2 IS NOT NULL AND applicant_race_2 <> '';
INSERT INTO ApplicantRace (application_id, race, race_col) SELECT ID, applicant_race_3::INT, 3 FROM Preliminary WHERE applicant_race_3 IS NOT NULL AND applicant_race_3 <> '';
INSERT INTO ApplicantRace (application_id, race, race_col) SELECT ID, applicant_race_4::INT, 4 FROM Preliminary WHERE applicant_race_4 IS NOT NULL AND applicant_race_4 <> '';
INSERT INTO ApplicantRace (application_id, race, race_col) SELECT ID, applicant_race_5::INT, 5 FROM Preliminary WHERE applicant_race_5 IS NOT NULL AND applicant_race_5 <> '';
INSERT INTO Coapplicant (application_id, sex, ethnicity) SELECT ID, co_applicant_sex::INT, co_applicant_ethnicity::INT FROM Preliminary WHERE co_applicant_sex IS NOT NULL;
INSERT INTO CoapplicantRace (application_id, race, race_col) SELECT ID, co_applicant_race_1::INT, 1 FROM Preliminary WHERE co_applicant_race_1 IS NOT NULL AND co_applicant_race_1 <> '';
INSERT INTO CoapplicantRace (application_id, race, race_col) SELECT ID, co_applicant_race_2::INT, 2 FROM Preliminary WHERE co_applicant_race_2 IS NOT NULL AND co_applicant_race_2 <> '';
INSERT INTO CoapplicantRace (application_id, race, race_col) SELECT ID, co_applicant_race_3::INT, 3 FROM Preliminary WHERE co_applicant_race_3 IS NOT NULL AND co_applicant_race_3 <> '';
INSERT INTO CoapplicantRace (application_id, race, race_col) SELECT ID, co_applicant_race_4::INT, 4 FROM Preliminary WHERE co_applicant_race_4 IS NOT NULL AND co_applicant_race_4 <> '';
INSERT INTO CoapplicantRace (application_id, race, race_col) SELECT ID, co_applicant_race_5::INT, 5 FROM Preliminary WHERE co_applicant_race_5 IS NOT NULL AND co_applicant_race_5 <> '';
INSERT INTO Location (county_code,
    msamd,
    state_code,
    census_tract,
    population,
    minority_population,
    hud_median_family_income,
    tract_to_msamd_income,
    number_of_owner_occupied_units,
    number_of_1_to_4_family_units) SELECT DISTINCT NULLIF(county_code, '')::INT, NULLIF(msamd, '')::INT, NULLIF(state_code, '')::INT, NULLIF(census_tract, '')::FLOAT(53), NULLIF(population, '')::INT, NULLIF(minority_population, '')::FLOAT(53), NULLIF(hud_median_family_income, '')::FLOAT(53), NULLIF(tract_to_msamd_income, '')::FLOAT(53), NULLIF(number_of_owner_occupied_units, '')::INT, NULLIF(number_of_1_to_4_family_units, '')::INT FROM Preliminary;

INSERT INTO Application (application_id,
    applicant_income_000s,
    respondent_id,
    sequence_number,
    action_taken,
    location_id,
    agency_code,
    property_type,
    owner_occupancy,
    as_of_year,
    loan_amount_000s,
    applicant_ethnicity,
    applicant_sex,
    loan_type,
    loan_purpose,
    preapproval,
    purchaser_type,
    hoepa_status,
    lien_status,
    edit_status,
    rate_spread,
    application_date_indicator) SELECT ID, NULLIF(applicant_income_000s, '')::INT, NULLIF(respondent_id, ''), NULLIF(sequence_number, '')::INT, NULLIF(action_taken, '')::INT, l.location_id, NULLIF(agency_code, '')::INT, NULLIF(property_type, '')::INT, NULLIF(owner_occupancy, '')::INT, NULLIF(as_of_year, '')::INT, NULLIF(loan_amount, '')::INT, NULLIF(applicant_ethnicity, '')::INT, NULLIF(applicant_sex, '')::INT, NULLIF(loan_type, '')::INT, NULLIF(loan_purpose, '')::INT, NULLIF(preapproval, '')::INT, NULLIF(purchaser_type, '')::INT, NULLIF(hoepa_status, '')::INT, NULLIF(lien_status, '')::INT, NULLIF(edit_status, '')::INT, NULLIF(rate_spread, '')::FLOAT(53), NULLIF(application_date_indicator, '')::INT FROM Preliminary p JOIN Location l ON
    concat(
    p.county_code, p.msamd,
    p.state_code,
    p.census_tract,
    p.population,
    p.minority_population,
    p.hud_median_family_income,
    p.tract_to_msamd_income,
    p.number_of_owner_occupied_units,
    p.number_of_1_to_4_family_units) = concat(
        l.county_code::TEXT, l.msamd::TEXT,
        l.state_code::TEXT,
        l.census_tract::TEXT,
        l.population::TEXT,
        l.minority_population::TEXT,
        l.hud_median_family_income::TEXT,
        l.tract_to_msamd_income::TEXT,
        l.number_of_owner_occupied_units::TEXT,
        l.number_of_1_to_4_family_units::TEXT
    );