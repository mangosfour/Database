-- The trainees of the Shang Xi Training Grounds spar in pairs
--
-- The Huojin (54586, 65470) and the Tushui (54587, 65471) are of factions that
-- are hostile to each other. They should only fight when they are attacked, but
-- they attacked each other on sight and ended in one heap in the hall. Now they
-- stay at their places and show sparring moves (emotes 507 to 511).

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 14 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.014 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 13 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.013' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- 0x00000002: CREATURE_FLAG_EXTRA_CIVILIAN, never attacks first and does not join the fight of another
    UPDATE `creature_template` SET `ExtraFlags` = `ExtraFlags` | 0x00000002 WHERE `Entry` IN (54586, 54587, 65470, 65471);

    DELETE FROM `creature_ai_scripts` WHERE `id` IN (5458604, 5458704, 6547004, 6547104);
    INSERT INTO `creature_ai_scripts`
        (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`,
         `event_param1`, `event_param2`, `event_param3`, `event_param4`,
         `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`, `comment`) VALUES
        (5458604, 54586, 1, 0, 100, 1, 2000, 4000, 2000, 4000, 10, 507, 509, 511, 'Huojin Trainee - Out of combat - Random sparring move'),
        (5458704, 54587, 1, 0, 100, 1, 2000, 4000, 2000, 4000, 10, 507, 508, 509, 'Tushui Trainee - Out of combat - Random sparring move'),
        (6547004, 65470, 1, 0, 100, 1, 2000, 4000, 2000, 4000, 10, 507, 509, 511, 'Huojin Trainee - Out of combat - Random sparring move'),
        (6547104, 65471, 1, 0, 100, 1, 2000, 4000, 2000, 4000, 10, 507, 508, 509, 'Tushui Trainee - Out of combat - Random sparring move');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 14, 'Sparring_Trainees',
         'The trainees of the Wandering Isle spar in pairs instead of fighting in one heap');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.014' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
