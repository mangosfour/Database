-- Fu's Pond changes when Min Dimwind is rescued
--
-- Aysa ends her exercise on the poles and joins Merchant Lorvo on the pier once Min is
-- rescued (quest 29419 complete), as in the original data. This happened only when the
-- quest was handed in, in front of the player. The script npc_min_dimwind changes the
-- markers at the rescue; the rows here cover login and travel. Min at the pond shared
-- the marker of Aysa and Lorvo. He gets one of his own (invisibility 5), because he
-- stays visible until he has reached his cart.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 23 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.023 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 22 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.022' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `creature_addon` SET `auras` = '75975' WHERE `guid` = 8500665;

    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57878 AND 57885;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57878, -3, 57877, 0, 'Quest 29419 neither complete nor rewarded: Aysa is on the poles'),
        (57879, 1, 47396, 0, 'Sees Min Dimwind at the pond'),
        (57880, -2, 57878, 57879, 'Until Min Dimwind has reached his cart'),
        (57881, 11, 47396, 0, 'Does not see Min Dimwind at the pond'),
        (57882, -1, 57877, 57881, 'Quest 29419 complete or rewarded: Min Dimwind has reached his cart'),
        (57883, 8, 29414, 0, 'Quest 29414 rewarded'),
        (57884, -3, 57883, 0, 'Quest 29414 not rewarded'),
        (57885, -1, 57877, 57884, 'Quest 29419 complete, 29414 not rewarded: Aysa is on the pier');

    DELETE FROM `spell_area` WHERE `area` = 5736 AND `spell` IN (47396, 84761, 90161, 94567, 95477);
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (47396, 5736, 0, 0, 0, 57880, 0, 0, 2, 1),
        (84761, 5736, 0, 0, 0, 57882, 0, 0, 2, 1),
        (90161, 5736, 0, 0, 0, 57885, 0, 0, 2, 1),
        (94567, 5736, 0, 0, 0, 57877, 0, 0, 2, 1),
        (95477, 5736, 0, 0, 0, 57878, 0, 0, 2, 1);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 23, 'Fus_Pond_After_Rescue',
         'Aysa and Lorvo are on the pier once Min Dimwind is rescued');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.023' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
