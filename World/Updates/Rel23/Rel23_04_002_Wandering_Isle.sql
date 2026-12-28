-- Repairs the data of the Wandering Isle, the starting area of the Pandaren:
-- the end of 'A New Fate', quest auras that worked the wrong way round, targets
-- of two quest items, graveyards, vendors and quest objects.
-- The choice of a faction also needs the script npc_spirit_of_master_shang_xi.
--
-- game_graveyard_zone, spell_area and spell_script_target are MyISAM: every
-- statement can be repeated if a later one fails.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 2 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.002 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 1 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.001' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- Aysa in Stormwind and Ji in Orgrimmar end 'A New Fate' (31450); the Spirit of
    -- Master Shang Xi opens the choice between them (ScriptDev3).
    DELETE FROM `creature` WHERE `guid` BETWEEN 8534667 AND 8534674 AND `id` IN (60566, 60570, 6491);
    INSERT INTO `creature`
        (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`,
         `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `DeathState`, `MovementType`) VALUES
        (8534667, 60566, 0, 1, 1, -9061.31, 433.76, 93.1392, 0.648932, 120, 0, 0, 334, 0, 0, 0),
        (8534668, 60570, 1, 1, 1, 1364.18, -4373.6, 26.13, 3.14, 120, 0, 0, 334, 0, 0, 0);

    UPDATE `creature_template` SET `NpcFlags` = `NpcFlags` | 1 WHERE `Entry` = 56013;
    DELETE FROM `script_binding` WHERE `ScriptName` = 'npc_spirit_of_master_shang_xi';
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_spirit_of_master_shang_xi', 56013, 0);

    -- The auras that show the quest givers start with these quests, they do not end with them.
    DELETE FROM `spell_area` WHERE (`spell` = 102395 AND `area` IN (5825, 5846)) OR
        (`spell` = 60922 AND `area` = 5829) OR (`spell` = 102398 AND `area` = 5835) OR
        (`spell` = 114611 AND `area` = 5834) OR (`spell` = 116421 AND `area` = 5848);
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`,
         `condition_id`, `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (60922, 5829, 29786, 1, 0, 0, 0, 0, 2, 1),
        (102395, 5825, 29419, 0, 0, 0, 0, 0, 2, 1),
        (102395, 5846, 29419, 0, 0, 0, 0, 0, 2, 1),
        (102398, 5835, 29523, 0, 0, 0, 0, 0, 2, 1),
        (114611, 5834, 29408, 1, 29408, 0, 0, 0, 2, 1),
        (116421, 5848, 29414, 1, 29414, 0, 0, 0, 2, 1);

    -- Targets of the Wind Stone (29523) and of Huo's Offerings (29422).
    DELETE FROM `spell_script_target` WHERE `entry` IN (102522, 106299);
    INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (102522, 1, 54787, 0),
        (106299, 1, 41200, 0);

    -- Graveyards and their Spirit Healers.
    DELETE FROM `game_graveyard_zone` WHERE `ghost_zone` = 5736;
    INSERT INTO `game_graveyard_zone` (`id`, `ghost_zone`, `faction`) VALUES
        (3295, 5736, 0), (3297, 5736, 0), (3299, 5736, 0), (3301, 5736, 0),
        (3303, 5736, 0), (3305, 5736, 0), (3307, 5736, 0);
    INSERT INTO `creature`
        (`guid`, `id`, `map`, `spawnMask`, `phaseMask`, `position_x`, `position_y`, `position_z`, `orientation`,
         `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `DeathState`, `MovementType`) VALUES
        (8534669, 6491, 860, 1, 1, 903.941, 4335.09, 243.735, 2.1293, 120, 0, 0, 4120, 0, 0, 0),
        (8534670, 6491, 860, 1, 1, 945.076, 4067.9, 199.724, 2.25148, 120, 0, 0, 4120, 0, 0, 0),
        (8534671, 6491, 860, 1, 1, 1236.27, 3560.11, 102.301, 4.74729, 120, 0, 0, 4120, 0, 0, 0),
        (8534672, 6491, 860, 1, 1, 648.916, 3041.11, 77.3114, 3.0282, 120, 0, 0, 4120, 0, 0, 0),
        (8534673, 6491, 860, 1, 1, 1068.58, 3267.88, 129.841, 2.93034, 120, 0, 0, 4120, 0, 0, 0),
        (8534674, 6491, 860, 1, 1, 407.503, 3565.25, 78.078, 4.46804, 120, 0, 0, 4120, 0, 0, 0);

    -- Goods of the vendors.
    DELETE FROM `npc_vendor` WHERE `entry` IN
        (57617, 57618, 57619, 57620, 57621, 57622, 57623, 65047,
         65049, 65050, 65052, 65053, 65087, 65091, 67185, 67186);
    INSERT INTO `npc_vendor` (`entry`, `item`) VALUES
        (57617, 5956), (57617, 2901), (57617, 2880), (57617, 3466),
        (57617, 3857), (57617, 18567), (57618, 5956), (57618, 2901),
        (57618, 2880), (57618, 3466), (57618, 3857), (57618, 18567),
        (57619, 117), (57619, 2287), (57619, 3770), (57619, 4540),
        (57619, 4541), (57619, 4542), (57619, 4536), (57619, 4538),
        (57619, 787), (57619, 4592), (57619, 4593), (57619, 4604),
        (57619, 4605), (57619, 4606), (57619, 159), (57619, 90659),
        (57619, 90660), (57620, 4470), (57620, 7005), (57620, 2901),
        (57620, 85663), (57620, 5956), (57620, 6256), (57620, 6217),
        (57620, 2678), (57620, 30817), (57620, 2320), (57620, 2880),
        (57620, 3371), (57620, 4289), (57620, 6529), (57620, 2604),
        (57620, 2324), (57620, 6260), (57620, 39354), (57620, 20815),
        (57620, 39505), (57621, 159), (57621, 90659), (57621, 90660),
        (57622, 5956), (57622, 2901), (57622, 2880), (57622, 3466),
        (57622, 3857), (57622, 18567), (57623, 2901), (57623, 5956),
        (57623, 2880), (57623, 3466), (57623, 18567), (57623, 3857),
        (65047, 117), (65047, 2287), (65047, 3770), (65047, 4540),
        (65047, 4541), (65047, 4542), (65047, 4536), (65047, 4538),
        (65047, 787), (65047, 4592), (65047, 4593), (65047, 4604),
        (65047, 4605), (65047, 4606), (65049, 159), (65049, 90659),
        (65049, 90660), (65050, 117), (65050, 2287), (65050, 3770),
        (65050, 4540), (65050, 4541), (65050, 4542), (65050, 4536),
        (65050, 4538), (65050, 787), (65050, 4592), (65050, 4593),
        (65050, 4604), (65050, 4605), (65050, 4606), (65052, 74636),
        (65052, 81406), (65052, 81414), (65053, 74636), (65053, 81406),
        (65053, 81407), (65053, 81414), (65053, 81415), (65087, 159),
        (65087, 4470), (65087, 4496), (65087, 4498), (65087, 4540),
        (65087, 5042), (65091, 5956), (65091, 2901), (65091, 2880),
        (65091, 3466), (65091, 3857), (65091, 18567), (67185, 4540),
        (67185, 4541), (67185, 4542), (67185, 4536), (67185, 4538),
        (67185, 159), (67185, 90659), (67185, 90660), (67186, 117),
        (67186, 2287), (67186, 3770), (67186, 787), (67186, 4592),
        (67186, 4593), (67186, 159), (67186, 90659), (67186, 90660);

    -- Turnips and bamboo stalks without loot share that of the others.
    UPDATE `gameobject_template` SET `data1` = 209639 WHERE `entry` = 209640;
    UPDATE `gameobject_template` SET `data1` = 211401 WHERE `entry` IN (211394, 211397, 211398, 211399, 211400);
    UPDATE `gameobject_template` SET `name` = 'Defaced Scroll of Wisdom'
        WHERE `entry` IN (209656, 209660, 209661, 209663);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 2, 'Wandering Isle',
         'Spawns, quest auras, graveyards and vendors of the Pandaren starting area');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.002' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
