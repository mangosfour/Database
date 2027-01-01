-- The objects of nine quests that the server reported as impossible
--
-- The templates come from the TrinityCore database (recorded from the 5.4 client). Three of
-- the quests can be done now: 31440 in Scholomance, 32300 and 32635 on the Isle of Thunder.
-- Their objects stand where Wowhead and the quest map data show them; the height is the
-- floor there. 29729, 30020, 30934, 30974 and 32814 were not in the final game, and 32371
-- needs scripts, so these get only the templates.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 27 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.027 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 26 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.026' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- The templates, as the 5.4 client got them
    INSERT INTO `gameobject_template` (`entry`, `type`, `displayId`, `name`, `IconName`, `castBarCaption`, `unk1`, `size`, `data0`, `data1`, `data2`, `data3`, `data4`, `data5`, `data6`, `data7`, `data8`, `data9`, `data10`, `data11`, `data12`, `data13`, `data14`, `data15`, `data16`, `data17`, `data18`, `data19`, `data20`, `data21`, `data22`, `data23`, `data24`, `data25`, `data26`, `data27`, `data28`, `data29`, `data30`, `data31`) VALUES
        (209593, 10, 9277, 'Detonator', '', '', '', 1, 0, 29729, 0, 3000, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (209985, 10, 10881, 'Firework Launcher', '', '', '', 5, 1691, 30020, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (209986, 10, 10881, 'Firework Launcher', '', '', '', 5, 1691, 30020, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (211679, 10, 9277, 'Test Quest Gear Icon', '', '', '', 1, 1690, 0, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (212375, 10, 11740, 'Iron Belly Spirits', '', '', '', 1, 43, 0, 0, 3000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (214101, 10, 255, 'In the Shadow of the Light', '', 'Destroying', '', 1, 93, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24585, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (214105, 10, 6894, 'Kel\'Thuzad\'s Deep Knowledge', '', 'Destroying', '', 1, 93, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24585, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (214106, 10, 6908, 'Forbidden Rites and other Rituals Necromantic', '', 'Destroying', '', 1, 93, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24585, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (214107, 10, 6893, 'The Dark Grimoire', '', 'Destroying', '', 1, 93, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24585, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (216625, 10, 13445, 'Memory Wine', '', '', '', 0.5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218731, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218732, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218733, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218734, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218735, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (218736, 10, 7213, 'Tactical Mana Bomb', '', '', '', 0.25, 43, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
        (219391, 10, 1787, 'Kor\'kron Cage', '', '', '', 1.25, 57, 0, 0, 3600000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

    -- The Four Tomes (31440), Enough with the Bombs! (32635) and Disarming Irony (32300)
    DELETE FROM `gameobject` WHERE `guid` BETWEEN 609471 AND 609480;
    INSERT INTO `gameobject` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
        (609471, 214101, 1007, 1, 1, 210.3, 34.7, 119.23, 0, 0, 0, 0, 1, 120, 255, 1),
        (609472, 214105, 1007, 1, 1, 259.0, 46.7, 113.41, 0, 0, 0, 0, 1, 120, 255, 1),
        (609473, 214106, 1007, 1, 1, 178.1, 119.6, 113.16, 0, 0, 0, 0, 1, 120, 255, 1),
        (609474, 214107, 1007, 1, 1, 107.2, 104.1, 100.94, 0, 0, 0, 0, 1, 120, 255, 1),
        (609475, 218731, 1064, 1, 1, 5975, 5065, 13.81, 0, 0, 0, 0, 1, 120, 255, 1),
        (609476, 218732, 1064, 1, 1, 6114, 5214, 5.49, 0, 0, 0, 0, 1, 120, 255, 1),
        (609477, 218733, 1064, 1, 1, 6344, 5208, 26.6, 0, 0, 0, 0, 1, 120, 255, 1),
        (609478, 218734, 1064, 1, 1, 7282.5, 5945, 5.66, 0, 0, 0, 0, 1, 120, 255, 1),
        (609479, 218735, 1064, 1, 1, 7023, 5940, 28.57, 0, 0, 0, 0, 1, 120, 255, 1),
        (609480, 218736, 1064, 1, 1, 7092, 6152, 15.81, 0, 0, 0, 0, 1, 120, 255, 1);
    DELETE FROM `creature` WHERE `guid` BETWEEN 8534675 AND 8534677;
    INSERT INTO `creature` (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`, `curhealth`) VALUES
        (8534675, 64562, 1007, 1, 1, 203.549, 103.226, 132.036, 1.96896, 7200, 0, 0, 83),
        (8534676, 67663, 1064, 1, 1, 7176, 6312, 12.92, 0, 120, 0, 0, 1466630),
        (8534677, 67992, 1064, 1, 1, 6157, 5039, 37.62, 0, 120, 0, 0, 244004800);

    -- Jaina gives quest 32635 and takes it back; she is a boss, not level 3
    UPDATE `creature_template` SET `NpcFlags` = 2, `MinLevel` = 93, `MaxLevel` = 93, `MinLevelHealth` = 244004800, `MaxLevelHealth` = 244004800 WHERE `Entry` = 67992;
    DELETE FROM `quest_relations` WHERE `actor` = 0 AND `entry` = 67992 AND `quest` = 32635;
    INSERT INTO `quest_relations` (`actor`, `entry`, `quest`, `role`) VALUES (0, 67992, 32635, 0), (0, 67992, 32635, 1);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 27, 'Quest_Objects',
         'Adds the objects of nine quests, and three quest givers');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.027' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
