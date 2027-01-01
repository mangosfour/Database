-- The delivery carts and the firework launchers of the Wandering Isle can be used
-- with a click. The spells and the lines come from the SkyFire 5.4.8 database and
-- core; the scripts are in ScriptDev3 (wandering_isle_carts.cpp).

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

    IF v_version = 23 AND v_structure = 4 AND v_content = 7 THEN
        SELECT '* UPDATE SKIPPED *' AS `Status`,
               '23.04.007 is already current' AS `Detail`;
        LEAVE main;
    END IF;

    IF v_version IS NULL OR v_version <> 23 OR v_structure <> 4 OR v_content <> 6 THEN
        SELECT '* UPDATE FAILED *' AS `Status`,
               'database version must be exactly 23.04.006' AS `Failed gate`;
        LEAVE main;
    END IF;

    START TRANSACTION;

    -- The spells of the clicks: riding does not work on the ones that only stand there.
    DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (57710, 59497, 64507);
    INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `quest_start`, `quest_start_active`, `quest_end`, `cast_flags`, `condition_id`) VALUES
        (57710, 107784, 0, 0, 0, 1, 0),
        (59497, 114453, 0, 0, 0, 1, 0),
        (64507, 125961, 0, 0, 0, 1, 0);

    -- Nobody can attack the launchers.
    UPDATE `creature_template` SET `UnitFlags` = 295680 WHERE `Entry` = 64507;

    -- A firework flies at Zhao-Ren and reports back to its launcher.
    DELETE FROM `spell_script_target` WHERE `entry` IN (104855, 125969);
    INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (104855, 1, 55786, 0),
        (125969, 1, 64507, 0);

    DELETE FROM `script_binding` WHERE `ScriptName` IN (
        'npc_delivery_cart', 'npc_delivery_cart_stop', 'npc_firework_launcher', 'npc_zhao_ren');
    INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'npc_delivery_cart_stop', 57710, 0),
        (0, 'npc_delivery_cart_stop', 59497, 0),
        (0, 'npc_delivery_cart', 57208, 0),
        (0, 'npc_delivery_cart', 59496, 0),
        (0, 'npc_firework_launcher', 64507, 0),
        (0, 'npc_zhao_ren', 55786, 0);

    DELETE FROM `script_texts` WHERE `entry` IN (-1860066, -1860067, -1860068);
    INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1860066, 'That''s the way to do it!', 0, 0, 0, 0, 'aysa SAY_AYSA_FIREWORKS'),
        (-1860067, 'You''ve done it! Now quickly, let''s attack it while it''s grounded.', 0, 0, 0, 0, 'aysa SAY_AYSA_GROUNDED'),
        (-1860068, 'It''s down! Let''s finish it off.', 0, 0, 0, 0, 'aysa SAY_AYSA_GROUNDED_AGAIN');

    INSERT INTO `db_version`
        (`version`, `structure`, `content`, `description`, `comment`) VALUES
        (23, 4, 7, 'Wandering Isle Carts',
         'Delivery carts, firework launchers and Zhao-Ren can be used');

    COMMIT;

    SELECT '* UPDATE COMPLETE *' AS `Status`, '23.04.007' AS `Database version`;
END main$$

DELIMITER ;

CALL `update_mangos`();
DROP PROCEDURE IF EXISTS `update_mangos`;
