-- Master Shang Xi (53566) at the right place of the training grounds
--
-- He is spawned three times, one for each part of the story, and every player
-- saw all three from the start, with the same quests and question marks:
--   above the grounds   from the start
--   in the temple       once The Lesson of Stifled Pride (29524) is complete
--   at the bridge       once The Disciple's Challenge (29409) is complete
-- The last two now have a phase of their own, as the temple gates have.
-- Phase masks must fit 16 bits; 1024 and 2048 are free on this island.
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

    IF v_version = 23 AND v_structure = 4 AND v_content = 12 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.012 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 11 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.011' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `phase_definitions` WHERE `zoneId` = 5736 AND `entry` IN (6, 7);
    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57820 AND 57825;

    -- type 9 with value2 = 2: the quest is complete and not handed in; type 8: handed in; type -2: one of the two
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57820, 9, 29524, 2, 'Quest 29524 complete, not handed in'),
        (57821, 8, 29524, 0, 'Quest 29524 rewarded'),
        (57822, -2, 57820, 57821, 'Quest 29524 complete or rewarded: Master Shang Xi is in the temple'),
        (57823, 9, 29409, 2, 'Quest 29409 complete, not handed in'),
        (57824, 8, 29409, 0, 'Quest 29409 rewarded'),
        (57825, -2, 57823, 57824, 'Quest 29409 complete or rewarded: Master Shang Xi is at the bridge');

    INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `terrainswapmap`, `flags`, `condition_id`, `comment`) VALUES
        (5736, 6, 1024, 0, 0, 0, 57822, 'Master Shang Xi in the temple once quest 29524 is complete'),
        (5736, 7, 2048, 0, 0, 0, 57825, 'Master Shang Xi at the bridge once quest 29409 is complete');

    UPDATE `creature` SET `phaseMask` = 1024 WHERE `guid` = 8500638 AND `id` = 53566;
    UPDATE `creature` SET `phaseMask` = 2048 WHERE `guid` = 8500639 AND `id` = 53566;

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 12, 'Master_Shang_Xi_Phases',
         'Two copies of Master Shang Xi appear only when their quest is complete');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.012' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
