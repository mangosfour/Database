-- The Tushui trainees practise together
--
-- Update 23.04.014 gave each of them random moves. They are a class:
--   In the hall, Instructor Zhi (61411) shows a move every 5 seconds, and the
--   seven in front of him repeat it one second later.
--   Outside, seven stand in two rows without an instructor. The first of them
--   that hears no signal for 8 to 40 seconds leads, the others follow.
-- Signals: AI events 5, 6 and 8 for the emotes 507, 508 and 509.
-- Phase 1 is the fight (rows of 54587 and 65471 up to id ..03 need it), so the
-- rows here never change the phase while a trainee fights.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 15 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.015 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 14 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.014' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `creature_template` SET `AIName` = 'EventAI' WHERE `Entry` = 61411;

    DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 61411 OR
        `id` BETWEEN 5458704 AND 5458711 OR `id` BETWEEN 6547104 AND 6547107;

    INSERT INTO `creature_ai_scripts`
        (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`,
         `event_param1`, `event_param2`, `event_param3`, `event_param4`,
         `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`,
         `action2_type`, `action2_param1`, `action2_param2`, `action2_param3`,
         `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`, `comment`) VALUES
        (6141100, 61411, 1, 0, 100, 1, 3000, 3000, 5000, 5000,
         30, 1, 2, 3, 0, 0, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Out of combat - Choose a move'),
        (6141101, 61411, 1, 65533, 100, 1, 1, 1, 1, 1,
         5, 507, 0, 0, 22, 4, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 1 - Show move 507'),
        (6141102, 61411, 1, 65531, 100, 1, 1, 1, 1, 1,
         5, 508, 0, 0, 22, 5, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 2 - Show move 508'),
        (6141103, 61411, 1, 65527, 100, 1, 1, 1, 1, 1,
         5, 509, 0, 0, 22, 6, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 3 - Show move 509'),
        (6141104, 61411, 1, 65519, 100, 1, 1000, 1000, 1000, 1000,
         45, 5, 10, 0, 22, 0, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 4 - The class repeats move 507'),
        (6141105, 61411, 1, 65503, 100, 1, 1000, 1000, 1000, 1000,
         45, 6, 10, 0, 22, 0, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 5 - The class repeats move 508'),
        (6141106, 61411, 1, 65471, 100, 1, 1000, 1000, 1000, 1000,
         45, 8, 10, 0, 22, 0, 0, 0, 0, 0, 0, 0, 'Instructor Zhi - Phase 6 - The class repeats move 509'),
        (5458704, 54587, 30, 62, 100, 1, 5, 0, 0, 0,
         5, 507, 0, 0, 22, 7, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 507, follow (phase 7)'),
        (5458705, 54587, 30, 62, 100, 1, 6, 0, 0, 0,
         5, 508, 0, 0, 22, 7, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 508, follow (phase 7)'),
        (5458706, 54587, 30, 62, 100, 1, 8, 0, 0, 0,
         5, 509, 0, 0, 22, 7, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 509, follow (phase 7)'),
        (5458707, 54587, 7, 0, 100, 1, 0, 0, 0, 0,
         22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On evade - Set phase 0'),
        (5458708, 54587, 1, 222, 100, 1, 8000, 40000, 5000, 5000,
         30, 2, 3, 4, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - Out of combat, nobody leads - Lead: choose a move'),
        (5458709, 54587, 1, 65531, 100, 1, 1, 1, 1, 1,
         5, 507, 0, 0, 45, 5, 15, 0, 22, 5, 0, 0, 'Tushui Trainee - Phase 2 - Lead move 507 (phase 5: leader)'),
        (5458710, 54587, 1, 65527, 100, 1, 1, 1, 1, 1,
         5, 508, 0, 0, 45, 6, 15, 0, 22, 5, 0, 0, 'Tushui Trainee - Phase 3 - Lead move 508 (phase 5: leader)'),
        (5458711, 54587, 1, 65519, 100, 1, 1, 1, 1, 1,
         5, 509, 0, 0, 45, 8, 15, 0, 22, 5, 0, 0, 'Tushui Trainee - Phase 4 - Lead move 509 (phase 5: leader)'),
        (6547104, 65471, 30, 2, 100, 1, 5, 0, 0, 0,
         5, 507, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 507'),
        (6547105, 65471, 30, 2, 100, 1, 6, 0, 0, 0,
         5, 508, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 508'),
        (6547106, 65471, 30, 2, 100, 1, 8, 0, 0, 0,
         5, 509, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On signal - Repeat move 509'),
        (6547107, 65471, 7, 0, 100, 1, 0, 0, 0, 0,
         22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Tushui Trainee - On evade - Set phase 0');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 15, 'Tushui_Class',
         'The Tushui trainees repeat the moves of their instructor together');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.015' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
