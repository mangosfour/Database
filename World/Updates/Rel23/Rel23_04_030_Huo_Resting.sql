-- Huo sleeps in his brazier until his flames are fanned (quest 29422)
--
-- Needs the script npc_huo_resting of ScriptDev3, and a server that knows phases above
-- 16 bits.
--
-- The game has two of him: a small one in the brazier (57779), and the one who is awake,
-- stands before it and follows the player (54787). Only the second was there, from quest
-- 29421 on. He also stayed when he had left with the player.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 30 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.030 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 29 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.029' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- Before: quest 29422 neither complete nor rewarded. After: complete, or rewarded
    -- and quest 29423, in which he follows the player, not yet taken.
    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57905 AND 57911;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57905, 9, 29422, 2, 'Quest 29422 complete, not handed in'),
        (57906, 8, 29422, 0, 'Quest 29422 rewarded'),
        (57907, -2, 57905, 57906, 'Quest 29422 complete or rewarded'),
        (57908, -3, 57907, 0, 'Quest 29422 neither complete nor rewarded: Huo sleeps'),
        (57909, 22, 29423, 0, 'Quest 29423 neither taken nor rewarded'),
        (57910, -1, 57906, 57909, 'Quest 29422 rewarded, quest 29423 not taken'),
        (57911, -2, 57905, 57910, 'Huo is awake and waits beside his brazier');

    DELETE FROM `phase_definitions` WHERE `zoneId` = 5736 AND `entry` IN (19, 20);
    INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `terrainswapmap`, `flags`, `condition_id`, `comment`) VALUES
        (5736, 19, 262144, 0, 0, 0, 57908, 'Huo sleeps in his brazier until quest 29422 is complete'),
        (5736, 20, 524288, 0, 0, 0, 57911, 'Huo is awake, until he follows the player in quest 29423');

    DELETE FROM `creature` WHERE `guid` = 8534678;
    INSERT INTO `creature`
        (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`,
         `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `DeathState`, `MovementType`) VALUES
        (8534678, 57779, 860, 1, 262144, 0, 0, 1257.89, 3925.59, 127.856, 0.506145, 120, 0, 0, 43285, 0, 0, 0);

    -- The marker that hid him before is shared with Master Shang Xi in the temple.
    DELETE FROM `creature_addon` WHERE `guid` = 8500929;
    UPDATE `creature` SET `phaseMask` = 524288 WHERE `guid` = 8500929 AND `id` = 54787;

    DELETE FROM `script_binding` WHERE `ScriptName` IN ('spell_fan_the_flames', 'npc_huo_resting');
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_huo_resting', 57779, 0);

    UPDATE `spell_script_target` SET `targetEntry` = 57779 WHERE `entry` = 102522 AND `type` = 1;
    DELETE FROM `spell_script_target` WHERE `entry` IN (109090, 109095, 109105, 109109);
    INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (109090, 1, 57779, 0),
        (109095, 1, 57779, 0),
        (109105, 1, 57779, 0),
        (109109, 1, 57779, 0);

    DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 57779 AND `quest` = 29422 AND `role` = 1;
    INSERT INTO `quest_relations` (`actor`, `entry`, `quest`, `role`) VALUES
        (0, 57779, 29422, 1);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 30, 'Huo_Resting',
         'Huo sleeps in his brazier until his flames are fanned (quest 29422)');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.030' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
