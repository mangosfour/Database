-- The Shrine of Inner-Light (quests 29420, 29664, 29421 and 29422)
--
-- Needs the scripts npc_flame_spout and npc_huojin_monk_shrine of ScriptDev3, and a server
-- that knows phases above 16 bits and the quest objectives in conditions of type 9.
--
-- The tunnel is a gauntlet: the Huojin Monk warns the player, the ground lights up and
-- 2.4 seconds later fire shoots up for five seconds.
--
-- Five walls of fire stood there all the time. The one before Huo now goes when Master
-- Li Fei is beaten; the other four close the arena only during the fight. They cannot be
-- clicked open. The three braziers bless a player in the fight. Each burns from the
-- moment the player lights it in the quest The Challenger's Fires.
--
-- All 16 phases of the island were in use. Two were taken by the spirits in the temple,
-- who get markers of their own instead (invisibility 4 and 10).
--
-- Names for objects that showed "unk name": from the reference database where it has one,
-- otherwise after the model.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 28 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.028 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 27 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.027' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- The gauntlet.
    DELETE FROM `script_texts` WHERE `entry` = -1860071;
    INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1860071, 'The fire spirit is upset. It''s dangerous to enter the shrine now...', 0, 0, 0, 0, 'Huojin Monk - Player approaches');

    DELETE FROM `script_binding` WHERE `ScriptName` IN ('npc_flame_spout', 'npc_huojin_monk_shrine');
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_flame_spout', 59626, 0),
        (0, 'npc_huojin_monk_shrine', 60176, 0);

    -- Master Li Fei speaks when he is beaten.
    DELETE FROM `creature_ai_texts` WHERE `entry` = -400015;
    INSERT INTO `creature_ai_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-400015, 'You have earned the right to proceed. Huo lies beyond.', 0, 0, 0, 0, 'Master Li Fei - Beaten');

    UPDATE `creature_ai_scripts`
       SET `action1_type` = 1, `action1_param1` = -400015, `action1_param2` = 0, `action1_param3` = 0,
           `action2_type` = 33, `action2_param1` = 54734, `action2_param2` = 1, `action2_param3` = 0
     WHERE `id` = 5473402 AND `creature_id` = 54734;

    -- The temple spirits leave phases 2 and 4.
    UPDATE `creature` SET `phaseMask` = 1 WHERE `guid` IN (8501721, 8501722, 8501724);
    DELETE FROM `creature_addon` WHERE `guid` IN (8501721, 8501722, 8501724, 8500925, 8500926, 8500927);
    INSERT INTO `creature_addon`
        (`guid`, `mount`, `bytes1`, `b2_0_sheath`, `b2_1_pvp_state`, `emote`, `moveflags`, `auras`) VALUES
        (8501721, 0, 50331648, 1, 0, 0, 0, '82979'),
        (8501722, 0, 0, 1, 0, 0, 0, '23196'),
        (8501724, 0, 3, 1, 0, 0, 0, '23196'),
        (8500925, 0, 0, 1, 0, 0, 0, '102510'),
        (8500926, 0, 0, 1, 0, 0, 0, '102508'),
        (8500927, 0, 0, 1, 0, 0, 0, '102509');

    DELETE FROM `spell_area` WHERE `area` = 5736 AND `spell` IN (45640, 43398);
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (45640, 5736, 0, 0, 0, 57863, 0, 0, 2, 1),
        (43398, 5736, 0, 0, 0, 57866, 0, 0, 2, 1);

    -- The blessings belong to the fight.
    UPDATE `creature` SET `phaseMask` = 256 WHERE `guid` IN (8500925, 8500926, 8500927);

    -- The walls of fire and the burning braziers.
    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57894 AND 57904;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57894, 9, 29421, 2, 'Quest 29421 complete, not handed in'),
        (57895, 8, 29421, 0, 'Quest 29421 rewarded'),
        (57896, -2, 57894, 57895, 'Quest 29421 complete or rewarded: Master Li Fei is beaten'),
        (57897, -3, 57896, 0, 'Quest 29421 neither complete nor rewarded: fire bars the way to Huo'),
        (57898, 9, 29664, 4, 'Quest 29664 taken, second objective done'),
        (57899, 8, 29664, 0, 'Quest 29664 rewarded'),
        (57900, -2, 57898, 57899, 'The red brazier is lit'),
        (57901, 9, 29664, 5, 'Quest 29664 taken, third objective done'),
        (57902, -2, 57899, 57901, 'The blue brazier is lit'),
        (57903, 9, 29664, 6, 'Quest 29664 taken, fourth objective done'),
        (57904, -2, 57899, 57903, 'The violet brazier is lit');

    -- Objects have only 16 phases, creatures 32: two phases without objects
    -- move up and leave theirs to the braziers.
    UPDATE `phase_definitions` SET `phasemask` = 65536 WHERE `zoneId` = 5736 AND `entry` = 6;
    UPDATE `phase_definitions` SET `phasemask` = 131072 WHERE `zoneId` = 5736 AND `entry` = 7;
    UPDATE `creature` SET `phaseMask` = 65536 WHERE `guid` = 8500638 AND `id` = 53566;
    UPDATE `creature` SET `phaseMask` = 131072 WHERE `guid` = 8500639 AND `id` = 53566;

    UPDATE `phase_definitions` SET `condition_id` = 57897,
           `comment` = 'Wall of fire before Huo until Master Li Fei is beaten'
     WHERE `zoneId` = 5736 AND `phasemask` = 2;
    UPDATE `phase_definitions` SET `condition_id` = 57904,
           `comment` = 'The violet brazier burns once it is lit in quest 29664'
     WHERE `zoneId` = 5736 AND `phasemask` = 4;
    DELETE FROM `phase_definitions` WHERE `zoneId` = 5736 AND `entry` IN (17, 18);
    INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `terrainswapmap`, `flags`, `condition_id`, `comment`) VALUES
        (5736, 17, 1024, 0, 0, 0, 57900, 'The red brazier burns once it is lit in quest 29664'),
        (5736, 18, 2048, 0, 0, 0, 57902, 'The blue brazier burns once it is lit in quest 29664');

    UPDATE `gameobject` SET `phaseMask` = 2 WHERE `guid` = 600121 AND `id` = 209367;
    DELETE FROM `gameobject` WHERE `guid` = 600694 AND `id` = 209375;
    UPDATE `gameobject` SET `phaseMask` = 256 WHERE `guid` IN (600695, 600698, 600700) AND `id` = 209375;
    DELETE FROM `gameobject` WHERE `guid` IN (600696, 600697, 600699) AND `id` IN (209372, 209373, 209374);
    UPDATE `gameobject` SET `phaseMask` = 4, `state` = 0 WHERE `guid` = 600691 AND `id` = 209372;
    UPDATE `gameobject` SET `phaseMask` = 1024, `state` = 0 WHERE `guid` = 600692 AND `id` = 209374;
    UPDATE `gameobject` SET `phaseMask` = 2048, `state` = 0 WHERE `guid` = 600693 AND `id` = 209373;

    -- Master Li Fei has 12,240 health.
    UPDATE `creature_template`
       SET `HealthMultiplier` = 61.2, `MinLevelHealth` = 12240, `MaxLevelHealth` = 12240
     WHERE `entry` = 54734;
    UPDATE `gameobject_template` SET `flags` = `flags` | 16 WHERE `entry` IN (209367, 209375);

    -- Names.
    UPDATE `gameobject_template` SET `name` = 'Wall of Fire' WHERE `entry` IN (209367, 209375) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Scroll of Wisdom' WHERE `entry` IN (209657, 209658, 209659) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Brazier' WHERE `entry` IN (209800) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Pei-Wu Forest Gate' WHERE `entry` IN (210964, 211298) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Mandori Village Gate' WHERE `entry` IN (210965) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Broken Bamboo Stalk' WHERE `entry` IN (214879, 214883) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Bench' WHERE `entry` IN (210099) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Walking Stick' WHERE `entry` IN (209981) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Keg' WHERE `entry` IN (209988, 209989) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Temple Door' WHERE `entry` IN (209973) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Spirit Wall' WHERE `entry` IN (209922) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Stone Lamp' WHERE `entry` IN (210100) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Huojin Banner' WHERE `entry` IN (210102) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Detonator' WHERE `entry` IN (215344) AND `name` = 'unk name';
    UPDATE `gameobject_template` SET `name` = 'Tornado' WHERE `entry` IN (209685) AND `name` = 'unk name';

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 28, 'Shrine_Of_Inner_Light',
         'Fire gauntlet, walls of fire and blessings of the shrine; object names');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.028' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
