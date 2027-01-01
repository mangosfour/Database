-- Master Shang Xi (53566) moves on with the story
--
-- Update 23.04.012 let his copies in the temple and at the bridge appear, but
-- the earlier ones stayed, so a player saw him in two or three places. Now a
-- player sees one of them:
--   above the grounds   until The Lesson of Stifled Pride (29524) is complete
--   in the temple       until The Disciple's Challenge (29409) is complete
--   at the bridge       from then on
-- When one of the two quests is abandoned, the copy that offers it is back.
-- phase_definitions is MyISAM and does not roll back: its rows are deleted first.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 13 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.013 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 12 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.012' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `phase_definitions` WHERE `zoneId` = 5736 AND `entry` IN (6, 8);
    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57826 AND 57828;

    -- type -3: not; type -1: both
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57826, -3, 57822, 0, 'Quest 29524 neither complete nor rewarded: Master Shang Xi is above the training grounds'),
        (57827, -3, 57825, 0, 'Quest 29409 neither complete nor rewarded'),
        (57828, -1, 57822, 57827, 'Quest 29524 complete, 29409 not yet: Master Shang Xi is in the temple');

    INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `terrainswapmap`, `flags`, `condition_id`, `comment`) VALUES
        (5736, 6, 1024, 0, 0, 0, 57828, 'Master Shang Xi in the temple from quest 29524 complete until quest 29409 is complete'),
        (5736, 8, 512, 0, 0, 0, 57826, 'Master Shang Xi above the training grounds until quest 29524 is complete');

    UPDATE `creature` SET `phaseMask` = 512 WHERE `guid` = 8500593 AND `id` = 53566;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 13, 'Master_Shang_Xi_Moves_On',
         'Master Shang Xi leaves his earlier place when the next one is reached');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.013' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
