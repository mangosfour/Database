-- Master Li Fei (54734, quest 29421) back to 7,200 health
--
-- 23.04.028 gave him the 12,240 health of a wiki page that names no game version. His
-- multiplier of 36 and the base health of level 5 make 7,200.

DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE PROCEDURE `update_mangos`()
main: BEGIN
    DECLARE v_version INT DEFAULT NULL;
    DECLARE v_structure INT DEFAULT NULL;
    DECLARE v_content INT DEFAULT NULL;
    DECLARE v_sql_message TEXT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_sql_message = MESSAGE_TEXT;
        ROLLBACK;
        SELECT '* UPDATE FAILED *' AS `Status`, v_sql_message AS `SQL error`;
    END;

    SELECT `version`, `structure`, `content`
      INTO v_version, v_structure, v_content
      FROM `db_version`
     ORDER BY `version` DESC, `structure` DESC, `content` DESC
     LIMIT 1;

    IF v_version = 23 AND v_structure = 4 AND v_content = 29 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.029 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 28 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.028' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `creature_template`
       SET `HealthMultiplier` = 36, `MinLevelHealth` = 7200, `MaxLevelHealth` = 7200
     WHERE `entry` = 54734;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 29, 'Master_Li_Fei_Health',
         'Master Li Fei of quest 29421 back to 7,200 health');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.029' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
