-- The special moves of Jaomin Ro, and the credit of the trainees
--
-- Jaomin Ro (54611) gets the script npc_jaomin_ro of ScriptDev3 with his leap
-- and his hawk dive. A server without that script goes on using his rows in
-- `creature_ai_scripts`.
--
-- The four trainees of the Shang Xi Training Grounds gave their credit to
-- target 6, which a health event does not have. It only worked through the
-- player who had hit the trainee first. Target 1 is the opponent.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 18 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.018 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 17 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.017' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `script_binding` WHERE `ScriptName` = 'npc_jaomin_ro';
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_jaomin_ro', 54611, 0);

    DELETE FROM `script_texts` WHERE `entry` IN (-1860069, -1860070);
    INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1860069, 'A Challenger approaches', 0, 0, 0, 0, 'jaomin SAY_JAOMIN_CHALLENGER'),
        (-1860070, 'Well fought. Master Shang will be pleased.', 0, 0, 0, 0, 'jaomin SAY_JAOMIN_WELL_FOUGHT');

    UPDATE `creature_ai_scripts` SET `action1_param2` = 1
     WHERE `id` IN (5458603, 5458703, 6547003, 6547103)
       AND `event_type` = 2 AND `action1_type` = 33 AND `action1_param2` = 6;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 18, 'Jaomin_Ro_Moves',
         'Special moves of Jaomin Ro, credit of the trainees');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.018' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
