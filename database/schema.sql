# National Anatomy Variation Registry (NAVR)
## Database Schema and Implementation Guide

---

## 1. DATABASE OVERVIEW

**Database Name:** navr_database  
**Recommended DBMS:** PostgreSQL 14+ or MySQL 8.0+  
**Character Set:** UTF8MB4 (for full Unicode support)  
**Collation:** utf8mb4_unicode_ci

---

## 2. DATABASE SCHEMA

### 2.1 CONTRIBUTORS TABLE
Stores information about faculty members submitting variations

```sql
CREATE TABLE contributors (
    contributor_id INT AUTO_INCREMENT PRIMARY KEY,
    faculty_name VARCHAR(200) NOT NULL,
    designation VARCHAR(100) NOT NULL,
    institution VARCHAR(300) NOT NULL,
    department VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    contact_number VARCHAR(20),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100) DEFAULT 'India',
    orcid_id VARCHAR(50),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_submissions INT DEFAULT 0,
    is_verified BOOLEAN DEFAULT FALSE,
    status ENUM('active', 'inactive', 'suspended') DEFAULT 'active',
    last_submission_date DATE,
    
    INDEX idx_institution (institution),
    INDEX idx_email (email),
    INDEX idx_state (state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.2 ANATOMICAL_REGIONS TABLE
Master table for anatomical regions

```sql
CREATE TABLE anatomical_regions (
    region_id INT AUTO_INCREMENT PRIMARY KEY,
    region_code VARCHAR(50) UNIQUE NOT NULL,
    region_name VARCHAR(150) NOT NULL,
    region_description TEXT,
    parent_region_id INT,
    display_order INT,
    is_active BOOLEAN DEFAULT TRUE,
    
    FOREIGN KEY (parent_region_id) REFERENCES anatomical_regions(region_id),
    INDEX idx_region_code (region_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.3 ANATOMICAL_STRUCTURES TABLE
Master table for specific anatomical structures

```sql
CREATE TABLE anatomical_structures (
    structure_id INT AUTO_INCREMENT PRIMARY KEY,
    structure_code VARCHAR(50) UNIQUE NOT NULL,
    structure_name VARCHAR(200) NOT NULL,
    structure_name_latin VARCHAR(200),
    region_id INT NOT NULL,
    structure_type ENUM('muscle', 'nerve', 'vessel', 'bone', 'organ', 'ligament', 'other'),
    ta_code VARCHAR(50),  -- Terminologia Anatomica code
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    
    FOREIGN KEY (region_id) REFERENCES anatomical_regions(region_id),
    INDEX idx_structure_code (structure_code),
    INDEX idx_region_id (region_id),
    INDEX idx_structure_type (structure_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.4 VARIATION_CATEGORIES TABLE
Master table for variation categories

```sql
CREATE TABLE variation_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_code VARCHAR(50) UNIQUE NOT NULL,
    category_name VARCHAR(150) NOT NULL,
    category_description TEXT,
    display_order INT,
    is_active BOOLEAN DEFAULT TRUE,
    
    INDEX idx_category_code (category_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.5 VARIATIONS TABLE (Main Table)
Core table storing all variation records

```sql
CREATE TABLE variations (
    variation_id INT AUTO_INCREMENT PRIMARY KEY,
    variation_reference_id VARCHAR(50) UNIQUE NOT NULL,  -- e.g., NAVR-2026-0001
    contributor_id INT NOT NULL,
    
    -- Classification
    region_id INT NOT NULL,
    structure_id INT NOT NULL,
    category_id INT NOT NULL,
    
    -- Variation Details
    variation_title VARCHAR(300) NOT NULL,
    detailed_description TEXT NOT NULL,
    prevalence_info VARCHAR(200),
    clinical_significance ENUM('high', 'moderate', 'low', 'academic'),
    
    -- Cadaver Information
    cadaver_id VARCHAR(100),
    observation_date DATE NOT NULL,
    cadaver_age INT,
    cadaver_sex ENUM('male', 'female', 'unknown'),
    laterality ENUM('bilateral', 'right', 'left', 'midline', 'na'),
    
    -- Additional Information
    keywords TEXT,
    references TEXT,
    notes TEXT,
    
    -- Metadata
    submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    verification_status ENUM('pending', 'verified', 'rejected') DEFAULT 'pending',
    verified_by INT,
    verification_date TIMESTAMP,
    is_published BOOLEAN DEFAULT TRUE,
    view_count INT DEFAULT 0,
    
    -- Ethics and Consent
    has_ethical_approval BOOLEAN DEFAULT TRUE,
    consent_obtained BOOLEAN NOT NULL,
    
    FOREIGN KEY (contributor_id) REFERENCES contributors(contributor_id),
    FOREIGN KEY (region_id) REFERENCES anatomical_regions(region_id),
    FOREIGN KEY (structure_id) REFERENCES anatomical_structures(structure_id),
    FOREIGN KEY (category_id) REFERENCES variation_categories(category_id),
    FOREIGN KEY (verified_by) REFERENCES contributors(contributor_id),
    
    INDEX idx_reference_id (variation_reference_id),
    INDEX idx_contributor (contributor_id),
    INDEX idx_region (region_id),
    INDEX idx_structure (structure_id),
    INDEX idx_category (category_id),
    INDEX idx_observation_date (observation_date),
    INDEX idx_verification_status (verification_status),
    FULLTEXT INDEX idx_fulltext_search (variation_title, detailed_description, keywords)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.6 VARIATION_IMAGES TABLE
Stores image files associated with variations

```sql
CREATE TABLE variation_images (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
    variation_id INT NOT NULL,
    image_filename VARCHAR(255) NOT NULL,
    image_path VARCHAR(500) NOT NULL,
    image_type VARCHAR(50),
    file_size INT,
    image_caption TEXT,
    image_view ENUM('anterior', 'posterior', 'lateral', 'medial', 'superior', 'inferior', 'other'),
    display_order INT DEFAULT 1,
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_primary BOOLEAN DEFAULT FALSE,
    
    FOREIGN KEY (variation_id) REFERENCES variations(variation_id) ON DELETE CASCADE,
    INDEX idx_variation_id (variation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.7 VARIATION_TAGS TABLE
For flexible tagging system

```sql
CREATE TABLE tags (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    tag_name VARCHAR(100) UNIQUE NOT NULL,
    tag_type ENUM('region', 'structure', 'category', 'clinical', 'custom'),
    usage_count INT DEFAULT 0,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_tag_name (tag_name),
    INDEX idx_tag_type (tag_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE variation_tags (
    variation_tag_id INT AUTO_INCREMENT PRIMARY KEY,
    variation_id INT NOT NULL,
    tag_id INT NOT NULL,
    
    FOREIGN KEY (variation_id) REFERENCES variations(variation_id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE,
    UNIQUE KEY unique_variation_tag (variation_id, tag_id),
    INDEX idx_variation_id (variation_id),
    INDEX idx_tag_id (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.8 USER_INTERACTIONS TABLE
Track user searches and interactions

```sql
CREATE TABLE user_interactions (
    interaction_id INT AUTO_INCREMENT PRIMARY KEY,
    variation_id INT,
    interaction_type ENUM('view', 'search', 'download', 'bookmark'),
    search_query VARCHAR(500),
    user_ip VARCHAR(50),
    interaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (variation_id) REFERENCES variations(variation_id),
    INDEX idx_variation_id (variation_id),
    INDEX idx_interaction_date (interaction_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

### 2.9 RELATED_VARIATIONS TABLE
Link related or similar variations

```sql
CREATE TABLE related_variations (
    relation_id INT AUTO_INCREMENT PRIMARY KEY,
    variation_id_1 INT NOT NULL,
    variation_id_2 INT NOT NULL,
    relationship_type ENUM('similar', 'complementary', 'contradictory', 'follow-up'),
    notes TEXT,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (variation_id_1) REFERENCES variations(variation_id) ON DELETE CASCADE,
    FOREIGN KEY (variation_id_2) REFERENCES variations(variation_id) ON DELETE CASCADE,
    UNIQUE KEY unique_relation (variation_id_1, variation_id_2),
    INDEX idx_variation_1 (variation_id_1),
    INDEX idx_variation_2 (variation_id_2)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 3. INITIAL DATA POPULATION

### 3.1 Populate Anatomical Regions

```sql
INSERT INTO anatomical_regions (region_code, region_name, region_description, display_order) VALUES
('HEAD_NECK', 'Head and Neck', 'Structures of the head and cervical region', 1),
('THORAX', 'Thorax', 'Thoracic cavity and chest wall structures', 2),
('ABDOMEN', 'Abdomen', 'Abdominal cavity and wall structures', 3),
('PELVIS', 'Pelvis and Perineum', 'Pelvic cavity and perineal structures', 4),
('UPPER_LIMB', 'Upper Limb', 'Shoulder, arm, forearm, and hand', 5),
('LOWER_LIMB', 'Lower Limb', 'Hip, thigh, leg, and foot', 6),
('BACK', 'Back', 'Vertebral column and posterior trunk', 7),
('NEURO', 'Neuroanatomy', 'Central and peripheral nervous system', 8),
('CARDIO', 'Cardiovascular System', 'Heart and blood vessels', 9),
('RESP', 'Respiratory System', 'Airways and lungs', 10),
('DIGEST', 'Digestive System', 'GI tract and accessory organs', 11),
('UROGEN', 'Urogenital System', 'Urinary and reproductive organs', 12);
```

### 3.2 Populate Variation Categories

```sql
INSERT INTO variation_categories (category_code, category_name, category_description, display_order) VALUES
('NUM', 'Numerical Variation', 'Variations in number of structures', 1),
('POS', 'Positional Variation', 'Variations in location or position', 2),
('MORPH', 'Morphological Variation', 'Variations in shape or form', 3),
('VASC', 'Vascular Variation', 'Blood vessel variations', 4),
('NEURAL', 'Neural Variation', 'Nerve and nervous system variations', 5),
('MUSC', 'Muscular Variation', 'Muscle variations', 6),
('SKEL', 'Skeletal Variation', 'Bone and skeletal variations', 7),
('ABSENT', 'Absence/Agenesis', 'Absence or failure to develop', 8),
('ACCESS', 'Accessory Structure', 'Additional or supernumerary structures', 9),
('FUSION', 'Fusion/Coalition', 'Abnormal fusion of structures', 10);
```

---

## 4. STORED PROCEDURES

### 4.1 Generate Reference ID

```sql
DELIMITER //

CREATE PROCEDURE generate_variation_reference_id(OUT ref_id VARCHAR(50))
BEGIN
    DECLARE year INT;
    DECLARE next_num INT;
    
    SET year = YEAR(CURDATE());
    
    SELECT COALESCE(MAX(CAST(SUBSTRING(variation_reference_id, -4) AS UNSIGNED)), 0) + 1
    INTO next_num
    FROM variations
    WHERE variation_reference_id LIKE CONCAT('NAVR-', year, '-%');
    
    SET ref_id = CONCAT('NAVR-', year, '-', LPAD(next_num, 4, '0'));
END//

DELIMITER ;
```

### 4.2 Search Variations

```sql
DELIMITER //

CREATE PROCEDURE search_variations(
    IN search_term VARCHAR(500),
    IN filter_region INT,
    IN filter_category INT,
    IN filter_significance VARCHAR(20),
    IN page_num INT,
    IN page_size INT
)
BEGIN
    DECLARE offset_val INT;
    SET offset_val = (page_num - 1) * page_size;
    
    SELECT 
        v.variation_id,
        v.variation_reference_id,
        v.variation_title,
        v.detailed_description,
        v.prevalence_info,
        v.clinical_significance,
        v.observation_date,
        v.submission_date,
        c.faculty_name,
        c.institution,
        ar.region_name,
        ast.structure_name,
        vc.category_name
    FROM variations v
    JOIN contributors c ON v.contributor_id = c.contributor_id
    JOIN anatomical_regions ar ON v.region_id = ar.region_id
    JOIN anatomical_structures ast ON v.structure_id = ast.structure_id
    JOIN variation_categories vc ON v.category_id = vc.category_id
    WHERE v.is_published = TRUE
        AND v.verification_status = 'verified'
        AND (search_term IS NULL OR 
             MATCH(v.variation_title, v.detailed_description, v.keywords) 
             AGAINST(search_term IN NATURAL LANGUAGE MODE))
        AND (filter_region IS NULL OR v.region_id = filter_region)
        AND (filter_category IS NULL OR v.category_id = filter_category)
        AND (filter_significance IS NULL OR v.clinical_significance = filter_significance)
    ORDER BY v.submission_date DESC
    LIMIT page_size OFFSET offset_val;
END//

DELIMITER ;
```

### 4.3 Get Variation Statistics

```sql
DELIMITER //

CREATE PROCEDURE get_registry_statistics()
BEGIN
    -- Total variations
    SELECT COUNT(*) as total_variations FROM variations WHERE is_published = TRUE;
    
    -- Total contributors
    SELECT COUNT(DISTINCT contributor_id) as total_contributors FROM variations WHERE is_published = TRUE;
    
    -- Total institutions
    SELECT COUNT(DISTINCT institution) as total_institutions FROM contributors;
    
    -- Variations by region
    SELECT 
        ar.region_name,
        COUNT(v.variation_id) as count
    FROM anatomical_regions ar
    LEFT JOIN variations v ON ar.region_id = v.region_id AND v.is_published = TRUE
    GROUP BY ar.region_id, ar.region_name
    ORDER BY count DESC;
    
    -- Variations by category
    SELECT 
        vc.category_name,
        COUNT(v.variation_id) as count
    FROM variation_categories vc
    LEFT JOIN variations v ON vc.category_id = v.category_id AND v.is_published = TRUE
    GROUP BY vc.category_id, vc.category_name
    ORDER BY count DESC;
END//

DELIMITER ;
```

---

## 5. INDEXES FOR OPTIMIZATION

```sql
-- Additional composite indexes for common queries
CREATE INDEX idx_variation_search ON variations(region_id, category_id, verification_status);
CREATE INDEX idx_contributor_stats ON variations(contributor_id, submission_date);
CREATE INDEX idx_published_variations ON variations(is_published, verification_status, submission_date);
```

---

## 6. VIEWS FOR COMMON QUERIES

### 6.1 Published Variations View

```sql
CREATE VIEW vw_published_variations AS
SELECT 
    v.variation_id,
    v.variation_reference_id,
    v.variation_title,
    v.detailed_description,
    v.prevalence_info,
    v.clinical_significance,
    v.observation_date,
    v.submission_date,
    v.view_count,
    c.faculty_name,
    c.designation,
    c.institution,
    c.email,
    ar.region_name,
    ar.region_code,
    ast.structure_name,
    ast.structure_name_latin,
    vc.category_name,
    vc.category_code,
    v.cadaver_sex,
    v.laterality,
    v.keywords
FROM variations v
JOIN contributors c ON v.contributor_id = c.contributor_id
JOIN anatomical_regions ar ON v.region_id = ar.region_id
JOIN anatomical_structures ast ON v.structure_id = ast.structure_id
JOIN variation_categories vc ON v.category_id = vc.category_id
WHERE v.is_published = TRUE AND v.verification_status = 'verified';
```

### 6.2 Contributor Statistics View

```sql
CREATE VIEW vw_contributor_statistics AS
SELECT 
    c.contributor_id,
    c.faculty_name,
    c.institution,
    c.state,
    COUNT(v.variation_id) as total_submissions,
    COUNT(CASE WHEN v.verification_status = 'verified' THEN 1 END) as verified_submissions,
    MAX(v.submission_date) as last_submission_date,
    SUM(v.view_count) as total_views
FROM contributors c
LEFT JOIN variations v ON c.contributor_id = v.contributor_id
GROUP BY c.contributor_id, c.faculty_name, c.institution, c.state;
```

---

## 7. SAMPLE QUERIES

### 7.1 Search by keyword

```sql
SELECT * FROM vw_published_variations
WHERE variation_title LIKE '%palmaris%' 
   OR detailed_description LIKE '%palmaris%'
ORDER BY submission_date DESC;
```

### 7.2 Get all variations for a specific structure

```sql
SELECT * FROM vw_published_variations
WHERE structure_name = 'Sciatic nerve'
ORDER BY observation_date DESC;
```

### 7.3 Get top contributors

```sql
SELECT 
    faculty_name,
    institution,
    total_submissions,
    verified_submissions,
    total_views
FROM vw_contributor_statistics
ORDER BY verified_submissions DESC
LIMIT 10;
```

### 7.4 Get variations by clinical significance

```sql
SELECT 
    variation_reference_id,
    variation_title,
    region_name,
    structure_name,
    clinical_significance
FROM vw_published_variations
WHERE clinical_significance = 'high'
ORDER BY submission_date DESC;
```

---

## 8. BACKUP AND MAINTENANCE

### 8.1 Regular Backup Script

```bash
#!/bin/bash
# Daily backup script
BACKUP_DIR="/var/backups/navr"
DATE=$(date +%Y%m%d_%H%M%S)
mysqldump -u root -p navr_database > $BACKUP_DIR/navr_backup_$DATE.sql
gzip $BACKUP_DIR/navr_backup_$DATE.sql
# Keep only last 30 days
find $BACKUP_DIR -name "navr_backup_*.sql.gz" -mtime +30 -delete
```

### 8.2 Database Optimization

```sql
-- Run weekly
OPTIMIZE TABLE variations;
OPTIMIZE TABLE variation_images;
ANALYZE TABLE variations;
```

---

## 9. SECURITY CONSIDERATIONS

1. **User Authentication**: Implement role-based access control (RBAC)
   - Admin: Full access
   - Verified Contributor: Submit and edit own variations
   - Public: Read-only access

2. **Data Encryption**: 
   - Use SSL/TLS for database connections
   - Encrypt sensitive fields (email, contact)

3. **Input Validation**: 
   - Sanitize all user inputs
   - Use prepared statements for SQL queries

4. **Backup Security**:
   - Encrypt backup files
   - Store offsite backups

---

## 10. SCALABILITY RECOMMENDATIONS

1. **Partitioning**: Partition variations table by year
2. **Caching**: Implement Redis for frequently accessed data
3. **CDN**: Use CDN for image storage and delivery
4. **Read Replicas**: Set up read replicas for search queries
5. **Archive Old Data**: Move variations older than 10 years to archive tables

---

**Database Version**: 1.0  
**Last Updated**: February 2026  
**Maintainer**: NAVR Technical Team
