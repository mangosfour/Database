-- A beaten trainee stops fighting
--
-- The trainees of the Shang Xi Training Grounds (54586, 54587, 65470, 65471)
-- yield at 1 health, turn friendly and leave 3 seconds later. Until then they
-- went on hitting the player, because the step that ends the fight was lost.
-- They also stayed friendly after their respawn, so nobody could fight them
-- again until the server was restarted.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 16 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.016 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 15 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.015' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `creature_ai_scripts` WHERE `id` IN
        (5458605, 5458606, 5458712, 5458713, 6547005, 6547006, 6547108, 6547109);

    -- the attack itself is allowed again by the first row of each trainee (on respawn, action 20)
    INSERT INTO `creature_ai_scripts`
        (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`,
         `event_param1`, `event_param2`, `event_param3`, `event_param4`,
         `action1_type`, `action1_param1`, `action1_param2`,
         `action2_type`, `action2_param1`, `action2_param2`, `comment`) VALUES
        (5458605, 54586, 2, 65533, 100, 0, 1, 0, 0, 0,
         20, 0, 0, 21, 0, 1, 'Huojin Trainee - Between 0-1% Health - Stop attacking and following'),
        (5458606, 54586, 11, 0, 100, 0, 0, 0, 0, 0,
         21, 1, 0, 2, 0, 0, 'Huojin Trainee - On Respawn - Follow the opponent again, own faction'),
        (5458712, 54587, 2, 65533, 100, 0, 1, 0, 0, 0,
         20, 0, 0, 21, 0, 1, 'Tushui Trainee - Between 0-1% Health - Stop attacking and following'),
        (5458713, 54587, 11, 0, 100, 0, 0, 0, 0, 0,
         21, 1, 0, 2, 0, 0, 'Tushui Trainee - On Respawn - Follow the opponent again, own faction'),
        (6547005, 65470, 2, 65533, 100, 0, 1, 0, 0, 0,
         20, 0, 0, 21, 0, 1, 'Huojin Trainee - Between 0-1% Health - Stop attacking and following'),
        (6547006, 65470, 11, 0, 100, 0, 0, 0, 0, 0,
         21, 1, 0, 2, 0, 0, 'Huojin Trainee - On Respawn - Follow the opponent again, own faction'),
        (6547108, 65471, 2, 65533, 100, 0, 1, 0, 0, 0,
         20, 0, 0, 21, 0, 1, 'Tushui Trainee - Between 0-1% Health - Stop attacking and following'),
        (6547109, 65471, 11, 0, 100, 0, 0, 0, 0, 0,
         21, 1, 0, 2, 0, 0, 'Tushui Trainee - On Respawn - Follow the opponent again, own faction');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 16, 'Trainees_Yield',
         'A beaten trainee of the Wandering Isle stops attacking');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.016' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
