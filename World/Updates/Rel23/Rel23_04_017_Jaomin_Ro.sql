-- Jaomin Ro has to be beaten
--
-- Quest 29409 (The Disciple's Challenge) was complete as soon as the player
-- chose "I am ready to challenge you, Jaomin!": the core counts closing that
-- menu as talking to the quest target. He has no menu of his own. While the
-- quest is in the log, spell 102429 lets the player attack him, as 102403 does
-- for the trainees. Below 10% health he gives the credit, salutes, ends the
-- fight and goes back to his place.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 17 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.017 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 16 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.016' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- the menu, its script and its condition
    UPDATE `creature_template` SET `NpcFlags` = 0, `GossipMenuId` = 0 WHERE `Entry` = 54611;
    DELETE FROM `gossip_menu_option` WHERE `menu_id` = 57802;
    DELETE FROM `gossip_menu` WHERE `entry` = 57802;
    DELETE FROM `npc_text` WHERE `ID` = 100000;
    DELETE FROM `db_scripts` WHERE `script_type` = 2 AND `id` = 54611;
    DELETE FROM `conditions` WHERE `condition_entry` = 57815;

    -- Force Reaction Jaomin Po, from taking the quest to handing it in
    DELETE FROM `spell_area` WHERE `spell` = 102429;
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (102429, 5834, 29409, 1, 29409, 0, 0, 0, 2, 1),
        (102429, 5843, 29409, 1, 29409, 0, 0, 0, 2, 1);

    DELETE FROM `creature_ai_texts` WHERE `entry` IN (-400013, -400014);
    INSERT INTO `creature_ai_texts` (`entry`, `content_default`, `type`, `emote`, `comment`) VALUES
        (-400013, 'A Challenger approaches', 0, 0, 'Jaomin Ro - On Aggro'),
        (-400014, 'Well fought. Master Shang will be pleased.', 0, 66, 'Jaomin Ro - Beaten');

    -- phase 1: beaten
    DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 54611;
    INSERT INTO `creature_ai_scripts`
        (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`,
         `event_param1`, `event_param2`, `event_param3`, `event_param4`,
         `action1_type`, `action1_param1`, `action1_param2`,
         `action2_type`, `action2_param1`, `action2_param2`,
         `action3_type`, `action3_param1`, `action3_param2`, `comment`) VALUES
        (5461101, 54611, 11, 0, 100, 0, 0, 0, 0, 0,
         42, 1, 0, 2, 0, 0, 0, 0, 0, 'Jaomin Ro - On Respawn - Cannot die, own faction'),
        (5461102, 54611, 4, 0, 100, 0, 0, 0, 0, 0,
         1, -400013, 0, 0, 0, 0, 0, 0, 0, 'Jaomin Ro - On Aggro - Say'),
        (5461103, 54611, 2, 2, 100, 0, 10, 0, 0, 0,
         33, 54611, 1, 1, -400014, 0, 2, 35, 0, 'Jaomin Ro - Below 10% Health - Credit, say and salute, friendly'),
        (5461104, 54611, 2, 2, 100, 0, 10, 0, 0, 0,
         20, 0, 0, 21, 0, 1, 22, 1, 0, 'Jaomin Ro - Below 10% Health - Stop attacking and following, phase 1'),
        (5461105, 54611, 0, 65533, 100, 0, 1000, 1000, 0, 0,
         24, 0, 0, 0, 0, 0, 0, 0, 0, 'Jaomin Ro - Beaten - End the fight'),
        (5461106, 54611, 7, 0, 100, 0, 0, 0, 0, 0,
         20, 1, 0, 21, 1, 0, 22, 0, 0, 'Jaomin Ro - On Evade - Attack and follow again, phase 0'),
        (5461107, 54611, 21, 0, 100, 0, 0, 0, 0, 0,
         2, 0, 0, 0, 0, 0, 0, 0, 0, 'Jaomin Ro - On Reached Home - Own faction');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 17, 'Jaomin_Ro',
         'Jaomin Ro of the Wandering Isle has to be beaten in a fight');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.017' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
