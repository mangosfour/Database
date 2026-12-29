-- Area of the spell that lets a player fight Jaomin Ro
--
-- 23.04.017 gave spell 102429 in the Shang Xi Training Grounds (5834), where the
-- client data does not allow it: taking quest 29409 there showed "You are in the
-- wrong zone." The client allows it in the Dawning Valley and the Tranquil Grotto.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 21 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.021 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 20 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.020' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `spell_area` SET `area` = 5825 WHERE `spell` = 102429 AND `area` = 5834 AND `quest_start` = 29409;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 21, 'Jaomin_Ro_Area',
         'Spell 102429 for quest 29409 only where the client allows it');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.021' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
