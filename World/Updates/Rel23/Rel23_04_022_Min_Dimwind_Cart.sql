-- Min Dimwind stays at his cart
--
-- After his rescue (quest 29419) Min runs to his cart and another copy of him takes
-- his place there. That copy could be seen only once the quest was handed in, so he
-- vanished in front of the player. He now has a marker of his own (invisibility 7),
-- which the script npc_min_dimwind gives when he has arrived. Who comes back later
-- gets it with the zone.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 22 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.022 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 21 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.021' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    UPDATE `creature_addon` SET `auras` = '49414' WHERE `guid` = 8500715;

    DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57875 AND 57877;
    INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57875, 9, 29419, 2, 'Quest 29419 complete, not handed in'),
        (57876, 8, 29419, 0, 'Quest 29419 rewarded'),
        (57877, -2, 57875, 57876, 'Quest 29419 complete or rewarded');

    DELETE FROM `spell_area` WHERE `spell` = 84761 AND `area` = 5736;
    INSERT INTO `spell_area`
        (`spell`, `area`, `quest_start`, `quest_start_active`, `quest_end`, `condition_id`,
         `aura_spell`, `racemask`, `gender`, `autocast`) VALUES
        (84761, 5736, 0, 0, 0, 57877, 0, 0, 2, 1);

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 22, 'Min_Dimwind_Cart',
         'Min Dimwind stays at his cart after quest 29419');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.022' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
