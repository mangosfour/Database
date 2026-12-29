-- -------------------------------------------------------------------------
-- The pets of hunters keep the specialization the player chose.
-- Structural update: 23.03.001 -> 23.04.001.
-- -------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE PROCEDURE `update_mangos`()
main: BEGIN
    DECLARE v_version INT DEFAULT NULL;
    DECLARE v_structure INT DEFAULT NULL;
    DECLARE v_content INT DEFAULT NULL;
    DECLARE v_is_current BOOL DEFAULT FALSE;
    DECLARE v_is_superseded BOOL DEFAULT FALSE;
    DECLARE v_column_count INT DEFAULT 0;
    DECLARE v_sql_message TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_sql_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT '* UPDATE FAILED *' AS `Status`, v_sql_message AS `SQL error`;
        RESIGNAL;
    END;

    SELECT `version`, `structure`, `content`
      INTO v_version, v_structure, v_content
      FROM `db_version`
     ORDER BY `version` DESC, `structure` DESC, `content` DESC
     LIMIT 1;

    SET v_is_current = COALESCE(
        v_version = 23 AND v_structure = 4 AND v_content = 1, FALSE);
    SET v_is_superseded = COALESCE(
        v_version > 23 OR
        (v_version = 23 AND
         (v_structure > 4 OR
          (v_structure = 4 AND v_content > 1))), FALSE);

    IF NOT v_is_current AND NOT v_is_superseded AND
       (v_version IS NULL OR v_version <> 23 OR
        v_structure <> 3 OR v_content <> 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'database version must be exactly 23.03.001';
    END IF;

    SELECT COUNT(*) INTO v_column_count
      FROM `information_schema`.`columns`
     WHERE `table_schema` = DATABASE()
       AND `table_name` = 'character_pet' AND `column_name` = 'specialization';

    IF NOT v_is_current AND NOT v_is_superseded AND v_column_count = 0 THEN
        ALTER TABLE `character_pet`
            ADD COLUMN `specialization` SMALLINT(5) UNSIGNED NOT NULL DEFAULT 0
            COMMENT 'The specialization of a hunter''s pet (ChrSpecialization.dbc), 0 = that of its family.'
            AFTER `PetType`;
    END IF;

    SELECT COUNT(*) INTO v_column_count
      FROM `information_schema`.`columns`
     WHERE `table_schema` = DATABASE()
       AND `table_name` = 'character_pet' AND `column_name` = 'specialization';
    IF v_column_count <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'character_pet.specialization is missing';
    END IF;

    IF v_is_current OR v_is_superseded THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.001 postcondition is already satisfied' AS `Detail`;
        LEAVE main;
    END IF;

    START TRANSACTION;
    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 1, 'Pet_Specialization',
         'character_pet.specialization holds the specialization of the pets of hunters');
    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`,
           '23.04.001' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
