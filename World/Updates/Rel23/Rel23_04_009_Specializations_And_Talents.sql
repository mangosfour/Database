-- Specializations and talents of 5.4.8
--
-- * The class trainers can take back the specialization of a character, not
--   only the talents (option 19, GOSSIP_OPTION_UNLEARNSPECIALIZATION).
-- * Every character knows the hidden spell Mastery, which gives the first 8
--   points of mastery.
-- * The commands ".learn all_mypettalents" and ".modify tp" are gone: pets have
--   no talents, and there are no talent points to give.
-- * New characters no longer start with spells that a specialization gives, and
--   the armour passives no longer teach those of all specializations at once.
-- * The help of the reset commands no longer names the talents of pets.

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 9 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.009 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 8 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.008' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    DELETE FROM `gossip_menu_option` WHERE `option_id` = 19;

    -- the option follows the last one of each menu that offers to unlearn the talents
    CREATE TEMPORARY TABLE `tmp_spec_option` AS
        SELECT t.`menu_id`, MAX(o.`id`) + 1 AS `id`, MAX(t.`condition_id`) AS `condition_id`
          FROM (SELECT `menu_id`, `condition_id` FROM `gossip_menu_option`
                 WHERE `option_text` = 'I wish to unlearn my talents.') t
          JOIN `gossip_menu_option` o ON o.`menu_id` = t.`menu_id`
         GROUP BY t.`menu_id`;

    INSERT INTO `gossip_menu_option` (`menu_id`, `id`, `option_icon`, `option_text`, `option_id`, `npc_option_npcflag`, `condition_id`)
        SELECT `menu_id`, `id`, 0, 'I wish to unlearn my specialization.', 19, 16, `condition_id` FROM `tmp_spec_option`;

    DROP TEMPORARY TABLE `tmp_spec_option`;

    -- spells that a specialization gives, and that a character must not have before the choice
    DELETE FROM `playercreateinfo_spell` WHERE
        `Spell` = 114585 OR
        (`class` = 5 AND `Spell` = 77486) OR
        (`class` = 7 AND `Spell` = 89920) OR
        (`class` = 8 AND `Spell` IN (133, 79684)) OR
        (`class` = 11 AND `Spell` IN (79577, 84736, 84738));

    -- so the first button of a mage is Frostfire Bolt, not Fireball
    UPDATE `playercreateinfo_action` SET `action` = 44614 WHERE `class` = 8 AND `action` = 133 AND `type` = 0;

    -- Mastery: the base of 8 points; the spells of the specializations use it from level 80
    INSERT INTO `playercreateinfo_spell` (`race`, `class`, `Spell`, `Note`)
        SELECT DISTINCT `race`, `class`, 114585, 'Mastery' FROM `playercreateinfo`;

    DELETE FROM `spell_learn_spell` WHERE
        (`entry` = 11366 AND `SpellID` = 44448) OR
        (`entry` = 86524 AND `SpellID` IN (86113, 86536, 86537)) OR
        (`entry` = 86525 AND `SpellID` IN (86102, 86103, 86539)) OR
        (`entry` = 86526 AND `SpellID` IN (86101, 86110, 86535)) OR
        (`entry` = 86529 AND `SpellID` IN (86099, 86100, 86108));

    DELETE FROM `command` WHERE `command_text` IN ('learn all_mypettalents', 'modify tp');

    UPDATE `command` SET `help_text` = 'Syntax: .list talents\r\n\r\nShow the talents that the selected player, or you, chose.'
     WHERE `command_text` = 'list talents';
    UPDATE `command` SET `help_text` = 'Syntax: .reset specs [Playername]\r\n\r\nRemoves the talents and the specializations of all talent groups of the selected or named player. Playername can be the name of an offline character.'
     WHERE `command_text` = 'reset specs';
    UPDATE `command` SET `help_text` = 'Syntax: .reset talents [Playername]\r\n\r\nRemoves the talents and the specialization of the active talent group of the selected or named player.'
     WHERE `command_text` = 'reset talents';

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 9, 'Specializations_And_Talents',
         'Trainers unlearn the specialization, commands without use removed');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.009' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
